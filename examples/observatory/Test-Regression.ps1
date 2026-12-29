$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false

$verifier = Join-Path $PSScriptRoot 'Test-ObservationCards.ps1'
$cases = @(
    @{ Name = 'accepted batch'; Manifest = 'manifest.json'; Cards = 'pass'; Code = 0
        Expected = @('PASS: 3/3 captures meet the contract.') }
    @{ Name = 'ready cards with stale and incorrect values'; Manifest = 'manifest.json'; Cards = 'fail'; Code = 1
        Expected = @("fen-17 (fen.json): queue expected 'followup', got 'survey'.",
            "reed-22 (reed.json): exposure_ms expected '800', got '8'.",
            'FAIL: 1/3 captures meet the contract.') }
    @{ Name = 'different batch and unsorted corrections'; Manifest = 'alternate.json'; Cards = 'alternate'; Code = 0
        Expected = @('PASS: 1/1 captures meet the contract.') }
    @{ Name = 'missing and unrequested captures'; Manifest = 'alternate.json'; Cards = 'pass'; Code = 1
        Expected = @('arch.json: unknown or invalid capture.', 'halo-09: missing card.',
            'FAIL: 0/1 captures meet the contract.') }
    @{ Name = 'invalid manifest shape'; Manifest = 'pass/arch.json'; Cards = 'pass'; Code = 2
        Expected = @('INPUT ERROR: Manifest must contain a nonempty revisions array.') }
)

foreach ($case in $cases) {
    $manifest = Join-Path $PSScriptRoot $case.Manifest
    $cards = Join-Path $PSScriptRoot $case.Cards
    $lines = @(pwsh -NoProfile -File $verifier -Manifest $manifest -Cards $cards)
    $code = $LASTEXITCODE
    $missing = @($case.Expected | Where-Object { $_ -cnotin $lines })
    if ($code -ne $case.Code -or $missing.Count -gt 0) {
        throw "$($case.Name): expected exit $($case.Code), got $code.`n$($lines -join "`n")"
    }
    Write-Output "PASS: $($case.Name)"
}
Write-Output "PASS: $($cases.Count)/$($cases.Count) regression cases."
