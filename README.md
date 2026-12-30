# Done Yet?

[简体中文](README.zh-CN.md)

When AI-built work repeatedly comes back marked “passed” but still needs rework, use `project-commander` to check what was delivered and `workflow-distiller` to turn accepted fixes into a reusable Codex skill.

**“3/3 cards ready.” Would you accept the batch?**

At a fictional observatory, three saved observation cards say `ready`. Open two of them and the delivery falls apart.

| Input in the current manifest | Saved card | Decision |
| --- | --- | --- |
| `arch-05` → `survey`, 2500 ms | `survey`, 2500 ms | Pass |
| `fen-17` revision 2 → `followup` | `survey` from revision 1 | Return |
| `reed-22` → 800 ms | 8 ms | Return |

**Actual acceptance: 1/3. Return the batch.** Taking the highest revision per capture, regardless of row order, fixes the stale queue. Exposure still needs its own check of both the number and the unit.

## Try it in one minute

PowerShell 7.4 or later is recommended. Run the commands from the folder containing `examples/` and `skills/`, whether you downloaded the ZIP or have a checkout. The checker only reads the supplied files and needs no account, hardware, or third-party package.

```powershell
pwsh -NoProfile -File ./examples/observatory/Test-ObservationCards.ps1 -Manifest ./examples/observatory/manifest.json -Cards ./examples/observatory/fail
pwsh -NoProfile -File ./examples/observatory/Test-ObservationCards.ps1 -Manifest ./examples/observatory/manifest.json -Cards ./examples/observatory/pass
```

The first command checks a deliberately flawed batch. Expect two field mismatches, `FAIL: 1/3 captures meet the contract.`, and exit code `1`. The second command should give `PASS: 3/3 captures meet the contract.` and exit code `0`. An invalid input manifest or unavailable cards directory gives exit code `2`.

Swap in your own paths for `-Manifest` and `-Cards` to check another batch in the same format. The [input contract and correction record](examples/observatory/OBSERVATION-CARDS.md) define the JSON fields and invariants. Run the bundled regression tests with `pwsh -NoProfile -File ./examples/observatory/Test-Regression.ps1`.

## Two manual Codex skills

| Skill | Use it when | What you get |
| --- | --- | --- |
| [project-commander](skills/project-commander/SKILL.md) | You need a forwardable brief or an acceptance decision backed by the delivered artifacts | A scoped brief, or a decision with evidence and a minimal reproduction for rework |
| [workflow-distiller](skills/workflow-distiller/SKILL.md) | You want a short request to carry forward an accepted correction | A candidate skill with parameter sources, an output contract, and a record of what was verified |

### When the second delivery fails

Suppose two successive deliveries send a capture to the wrong review queue. Before asking for another fix, Project Commander revisits the original requirement. The card must follow the highest revision, even when updates arrive out of order. Reverse the order of two revisions and check whether the queue changes. That comparison helps distinguish a selection bug from a problem with the queue mapping.

Two failed checks on one delivery count as one review. The pause applies only to the goal that failed twice.

### Install in one project

Download and extract the [v0.1.1 release ZIP](https://github.com/Willa1m/done-yet-skills/releases/download/v0.1.1/done-yet-skills-v0.1.1.zip). In the extracted folder containing `skills/`, choose `skills/project-commander/`, `skills/workflow-distiller/`, or both.

Copy each chosen directory, including `agents/openai.yaml`, into the target project's `.agents/skills/`. Create that parent directory if needed. Skip any skill whose target directory already exists to avoid overwriting it.

```text
<project>/.agents/skills/project-commander/SKILL.md
<project>/.agents/skills/workflow-distiller/SKILL.md
```

Open a Codex session in that project and invoke the skill explicitly by name. Each skill can be installed independently. To uninstall one, remove only its copied directory from the target project's `.agents/skills/`.

### Try both on the observatory example

To use these prompts as written, install the skills into the folder containing the examples and open that folder as your Codex project.

> $project-commander Review the cards in `examples/observatory/fail/` against `examples/observatory/OBSERVATION-CARDS.md` and `manifest.json` in that example directory. Use the bundled verifier on the saved files. Return a decision and a reproduction I can forward. Preserve the sample files.

> $workflow-distiller Use the correction record in `examples/observatory/OBSERVATION-CARDS.md` to draft a project skill I can invoke with “Prepare this batch’s observation cards.” Write the candidate to `draft/observation-cards/SKILL.md` after checking for an existing skill. Explain the prerequisite for generating new cards and which checks can run today.

The checker demonstrates deterministic file validation. The prompts exercise Codex’s interpretation and judgment. The checked-in batches, including the alternate batch, are public regression cases. For independent acceptance, reserve new in-scope inputs and their expected results before running the delivered version. The example includes no card generator. Skill instructions leave access and write permissions to the caller and the environment.

## License

[MIT](LICENSE) · Copyright © 2026 Willa1m
