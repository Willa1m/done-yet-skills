[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Manifest,
    [Parameter(Mandatory)][string]$Cards
)

$ErrorActionPreference = 'Stop'

function Read-JsonObject([string]$Path) {
    $json = Get-Content -LiteralPath $Path -Raw
    # PowerShell's object conversion can collapse duplicate keys.
    $document = [System.Text.Json.JsonDocument]::Parse($json)
    try {
        if ($document.RootElement.ValueKind -ne 'Object') { throw 'Expected a JSON object.' }
        Assert-UniqueKeys $document.RootElement
    } finally {
        $document.Dispose()
    }
    ConvertFrom-Json -InputObject $json -AsHashtable
}

function Assert-UniqueKeys([System.Text.Json.JsonElement]$Element) {
    if ($Element.ValueKind -eq 'Object') {
        $names = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
        foreach ($property in $Element.EnumerateObject()) {
            if (-not $names.Add($property.Name)) { throw "Duplicate JSON key '$($property.Name)'." }
            Assert-UniqueKeys $property.Value
        }
    } elseif ($Element.ValueKind -eq 'Array') {
        foreach ($item in $Element.EnumerateArray()) { Assert-UniqueKeys $item }
    }
}

function Test-Fields($Row) {
    return ($Row -is [System.Collections.IDictionary] -and
        $Row['capture'] -is [string] -and $Row['capture'] -cmatch '\A[a-z][a-z0-9-]*\z' -and
        $Row['queue'] -is [string] -and $Row['queue'] -cin @('survey', 'followup') -and
        $Row['exposure_ms'] -is [long] -and $Row['exposure_ms'] -gt 0)
}

try {
    $batch = Read-JsonObject $Manifest
    if ($batch['revisions'] -isnot [array] -or $batch['revisions'].Count -eq 0) {
        throw 'Manifest must contain a nonempty revisions array.'
    }
    $latest = @{}
    $seen = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    foreach ($row in $batch['revisions']) {
        if (-not (Test-Fields $row) -or $row['revision'] -isnot [long] -or $row['revision'] -lt 1) {
            throw 'Invalid capture, revision, queue, or exposure_ms in manifest.'
        }
        $id = $row['capture']
        if (-not $seen.Add("$id/$($row['revision'])")) { throw "Repeated revision for '$id'." }
        if (-not $latest.ContainsKey($id) -or $row['revision'] -gt $latest[$id]['revision']) {
            $latest[$id] = $row
        }
    }
    if (-not (Test-Path -LiteralPath $Cards -PathType Container)) { throw 'Cards directory is missing.' }
    $entries = @(Get-ChildItem -LiteralPath $Cards -Force | Sort-Object Name)
} catch {
    Write-Output "INPUT ERROR: $($_.Exception.Message)"
    exit 2
}

$groups = @{}
$errors = [System.Collections.Generic.List[string]]::new()
foreach ($entry in $entries) {
    if ($entry.PSIsContainer -or $entry.Extension -cne '.json') {
        $errors.Add("Unexpected entry '$($entry.Name)'.")
        continue
    }
    try {
        $card = Read-JsonObject $entry.FullName
    } catch {
        $errors.Add("$($entry.Name): $($_.Exception.Message)")
        continue
    }
    $id = $card['capture']
    if ($id -isnot [string] -or $id -cnotmatch '\A[a-z][a-z0-9-]*\z' -or -not $latest.ContainsKey($id)) {
        $errors.Add("$($entry.Name): unknown or invalid capture.")
        continue
    }
    if (-not $groups.ContainsKey($id)) { $groups[$id] = [System.Collections.Generic.List[object]]::new() }
    $groups[$id].Add(@{ Name = $entry.Name; Card = $card })
}

$passing = 0
foreach ($id in ($latest.Keys | Sort-Object)) {
    if (-not $groups.ContainsKey($id)) {
        $errors.Add("${id}: missing card.")
        continue
    }
    if ($groups[$id].Count -ne 1) {
        $errors.Add("${id}: expected one card, found $($groups[$id].Count).")
        continue
    }
    $entry = $groups[$id][0]
    $card = $entry.Card
    $expected = $latest[$id]
    $label = "$id ($($entry.Name))"
    if (-not (Test-Fields $card) -or $card['status'] -cne 'ready' -or $card['status'] -isnot [string]) {
        $errors.Add("${label}: invalid card fields or status.")
        continue
    }
    $before = $errors.Count
    foreach ($field in @('queue', 'exposure_ms')) {
        if ($card[$field] -cne $expected[$field]) {
            $errors.Add("${label}: $field expected '$($expected[$field])', got '$($card[$field])'.")
        }
    }
    if ($errors.Count -eq $before) { $passing++ }
}

$errors | Write-Output
if ($errors.Count -gt 0) {
    Write-Output "FAIL: $passing/$($latest.Count) captures meet the contract."
    exit 1
}
Write-Output "PASS: $passing/$($latest.Count) captures meet the contract."
exit 0
