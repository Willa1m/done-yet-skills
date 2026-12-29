# Lumen Ridge Observatory

This observatory and its batches are fictional. Reviewers use one saved card per image capture to find its review queue and exposure duration. The current batch is identified by its manifest.

## Public acceptance contract

Use the revision with the highest number for each capture. Revisions can arrive out of order. Deliver exactly one `ready` card per capture and no other entries in the output directory. The queue and exposure in milliseconds must match that revision. A manifest with missing required fields or duplicate revision numbers for the same capture is invalid. Report the input problem before producing cards from it.

The manifest is a UTF-8 JSON object with a nonempty `revisions` array. Each row has:

| Field | Value |
| --- | --- |
| `capture` | Lowercase ASCII letter followed by zero or more lowercase ASCII letters, digits, or hyphens |
| `revision` | Positive 64-bit integer |
| `queue` | `survey` or `followup` |
| `exposure_ms` | Positive 64-bit integer |

Each output is a UTF-8 `.json` file with one object containing `capture`, `status` (`ready`), `queue`, and `exposure_ms`. File names do not identify captures. The checker uses the required fields and allows additional metadata. JSON object keys must be unique. Save verification evidence outside the cards directory.

Run the checker with `-Manifest <file> -Cards <directory>`. It prints diagnostics and exits with `0` when the delivery passes, `1` when cards fail the contract, or `2` for an invalid or unreadable manifest or an unavailable cards directory.

## Correction record

- The first delivery used the first row it encountered for each capture. Reviewers returned a misrouted image when the corrected row arrived later in the file.
- Reviewers confirmed that the highest numbered revision is authoritative regardless of file order. They accepted the correction after checking both queue and exposure on the saved cards. The current fixture puts `fen-17` revision 2 before revision 1, so treating the last row as authoritative also fails.
- An operator suggested sending every capture to `followup` for convenience. Reviewers declined and kept the queue in the selected revision.
- An outreach event once asked for a separate visitor copy. That copy belonged to the event and is outside the nightly output contract.

The reusable procedure is to select the current manifest, validate the revisions, choose the highest revision per capture, write each card to the approved location, and check the saved result. This example ships a checker and prebuilt cards. A card generator, if needed in a real project, requires its own approved entry point.
