# Done Yet?

[简体中文](README.zh-CN.md)

**“3/3 cards ready.” Would you accept the batch?**

At a fictional observatory, three saved observation cards say `ready`. Open two of them and the delivery falls apart.

| Input in the current manifest | Saved card | Decision |
| --- | --- | --- |
| `arch-05` → `survey`, 2500 ms | `survey`, 2500 ms | Pass |
| `fen-17` revision 2 → `followup` | `survey` from revision 1 | Return |
| `reed-22` → 800 ms | 8 ms | Return |

**Actual acceptance: 1/3. Return the batch.** The next nightly run can reuse the correction: take the highest revision per capture, even when it appears earlier in the manifest.

## Try it in one minute

From the repository root, use PowerShell 7. The checker only reads the supplied files and needs no account, hardware, or third-party package.

```powershell
pwsh -NoProfile -File ./examples/observatory/Test-ObservationCards.ps1 -Manifest ./examples/observatory/manifest.json -Cards ./examples/observatory/fail
pwsh -NoProfile -File ./examples/observatory/Test-ObservationCards.ps1 -Manifest ./examples/observatory/manifest.json -Cards ./examples/observatory/pass
```

Expect `FAIL: 1/3 captures meet the contract.` (exit `1`) and then `PASS: 3/3 captures meet the contract.` (exit `0`). The failure output identifies both mismatched fields. An invalid input manifest or unavailable cards directory gives exit `2`.

Swap in your own paths for `-Manifest` and `-Cards` to check another batch in the same format. The [input contract and correction record](examples/observatory/OBSERVATION-CARDS.md) define the JSON fields and invariants. Run the bundled regression tests with `pwsh -NoProfile -File ./examples/observatory/Test-Regression.ps1`.

## Two manual Codex skills

| Skill | Use it when | What you get |
| --- | --- | --- |
| [project-commander](skills/project-commander/SKILL.md) | You need a forwardable brief or an acceptance decision backed by the delivered artifacts | A scoped brief, or a decision with evidence and a minimal reproduction for rework |
| [workflow-distiller](skills/workflow-distiller/SKILL.md) | You want a short request to carry forward an accepted correction | A candidate skill with parameter sources, an output contract, and a record of what was verified |

### Install in one project

From this checkout, copy only the skill directories you want into the target project's `.agents/skills/` directory. Create the parent directory if needed. If the target already has a directory with the same name, stop and review it before making any changes. Copy each directory whole, including `agents/openai.yaml`.

```text
<project>/.agents/skills/project-commander/SKILL.md
<project>/.agents/skills/workflow-distiller/SKILL.md
```

Open a Codex session in that project and invoke the skill explicitly by name. Each skill can be installed independently. To uninstall one, remove only its copied directory from the target project's `.agents/skills/`.

### Try both on the observatory example

To use these prompts as written, install the skills into this checkout and open it as the project.

> $project-commander Review the cards in `examples/observatory/fail/` against `examples/observatory/OBSERVATION-CARDS.md` and `manifest.json` in that example directory. Use the bundled verifier on the saved files. Return a decision and a reproduction I can forward. Preserve the sample files.

> $workflow-distiller Use the correction record in `examples/observatory/OBSERVATION-CARDS.md` to draft a project skill I can invoke with “Prepare this batch’s observation cards.” Write the candidate to `draft/observation-cards/SKILL.md` after checking for an existing skill. Explain the prerequisite for generating new cards and which checks can run today.

The checker demonstrates deterministic file validation. The prompts exercise Codex’s interpretation and judgment. The checked-in batches, including the alternate batch, are public regression cases. For independent acceptance, reserve new in-scope inputs and their expected results before running the delivered version. The example includes no card generator. Skill instructions leave access and write permissions to the caller and the environment.

## License

[MIT](LICENSE) · Copyright © 2026 Willa1m
