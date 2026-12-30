# Done Yet?

[English](README.md)

AI 交付反复出现“报告全过，成果还得返工”时，用 `project-commander` 核验交付实物，再用 `workflow-distiller` 把验收通过的修正整理成可复用的 Codex Skill。

**“3 张卡片全部就绪。”这批能收吗？**

一家虚构天文台的三张观测卡都标记为 `ready`。打开交付文件一核对，其中两张会把下游工作带偏。

| 本批清单要求 | 实际落盘 | 判定 |
| --- | --- | --- |
| `arch-05` → `survey`，2500 毫秒 | `survey`，2500 毫秒 | 通过 |
| `fen-17` 第 2 版 → `followup` | 沿用第 1 版的 `survey` | 退回 |
| `reed-22` → 800 毫秒 | 8 毫秒 | 退回 |

**实际通过 1/3，整批退回。** 每次采集按最大修订号取记录，无论它在清单中排在哪里，都能修正队列沿用旧值的问题。曝光时长还要单独核对数值和单位。

## 一分钟试用

建议使用 PowerShell 7.4 或更高版本。在同时包含 `examples/` 和 `skills/` 的目录运行以下命令，从 ZIP 解压或从仓库取得的文件都可以。验收器仅读取指定文件，无需账户、设备或第三方依赖。

```powershell
pwsh -NoProfile -File ./examples/observatory/Test-ObservationCards.ps1 -Manifest ./examples/observatory/manifest.json -Cards ./examples/observatory/fail
pwsh -NoProfile -File ./examples/observatory/Test-ObservationCards.ps1 -Manifest ./examples/observatory/manifest.json -Cards ./examples/observatory/pass
```

第一条命令用的是故意做错的样例，应列出两处字段差异，输出 `FAIL: 1/3 captures meet the contract.` 并以退出码 `1` 结束。第二条应输出 `PASS: 3/3 captures meet the contract.`，退出码为 `0`。清单无效或卡片目录不可用时，退出码为 `2`。

将 `-Manifest` 和 `-Cards` 替换为另一批数据的路径，即可按同一格式验收。[输入约定和修正记录](examples/observatory/OBSERVATION-CARDS.md) 列出了 JSON 字段及验收要求。运行 `pwsh -NoProfile -File ./examples/observatory/Test-Regression.ps1` 可执行随附回归测试。

## 两个手动调用的 Codex Skill

| Skill | 适用场景 | 交付内容 |
| --- | --- | --- |
| [project-commander](skills/project-commander/SKILL.md) | 要给开发派任务，或者要根据交付实物决定是否接收 | 可转发的任务书，或带证据的验收结论和最小返工复现 |
| [workflow-distiller](skills/workflow-distiller/SKILL.md) | 想用一句短指令复用已经验收的修正 | 候选 Skill，包含参数来源、输出约定和验证记录 |

### 连续两轮验收失败后怎么办

假设两个交付版本都把观测卡送错了队列。项目指挥官会先回看原始需求。即使修订顺序打乱，卡片也要采用修订号最高的记录。把两条修订的顺序对调，看看队列会不会跟着变。这个小实验能帮你判断，应该先查版本选择逻辑，还是先查队列映射。

同一版本有两项检查失败，只算一轮。连续两轮独立验收失败时，只暂停该目标的下一次返工。

### 安装到单个项目

下载并解压 [v0.1.1 发布 ZIP](https://github.com/Willa1m/done-yet-skills/releases/download/v0.1.1/done-yet-skills-v0.1.1.zip)。在解压后包含 `skills/` 的目录中，选择 `skills/project-commander/`、`skills/workflow-distiller/`，也可以两个都选。

将选中的完整目录复制到目标项目的 `.agents/skills/` 下，包括其中的 `agents/openai.yaml`。可以按需创建父目录。目标项目已有同名 Skill 时跳过该项，避免覆盖。

```text
<项目>/.agents/skills/project-commander/SKILL.md
<项目>/.agents/skills/workflow-distiller/SKILL.md
```

在目标项目中打开 Codex 会话，显式输入 Skill 名称。两个 Skill 可以独立安装。卸载时，只移除目标项目 `.agents/skills/` 下当初复制的对应目录。

### 用天文台示例试用两个 Skill

将 Skill 安装到包含示例的目录后，在 Codex 中打开该目录作为项目，即可原样使用下面的请求。

> $project-commander 按 `examples/observatory/OBSERVATION-CARDS.md` 和同目录的 `manifest.json` 验收 `examples/observatory/fail/`。用随附验收器检查落盘文件，给我验收结论，以及一段能转发给开发的复现说明。保留样例原件。

> $workflow-distiller 根据 `examples/observatory/OBSERVATION-CARDS.md` 里的修正记录，提炼一份下次只需说“出本批观测卡”就能调用的项目 Skill。先查有无现有 Skill，再把候选稿写到 `draft/observation-cards/SKILL.md`，说明生成新卡所需的前提，以及目前能做哪些校验。

验收脚本按固定规则核对文件，以上提示词用于检验 Codex 如何理解和执行流程。随仓库提供的各批数据都是公开回归样例，包括替换批次。独立验收应在执行交付版本前另留符合需求的新输入，并提前确定预期结果。示例只提供验收器和预先做好的卡片。Skill 在调用者和环境授予的访问与写入权限内工作。

## 许可证

[MIT](LICENSE) · Copyright © 2026 Willa1m
