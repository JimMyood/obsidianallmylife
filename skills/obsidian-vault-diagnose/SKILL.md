---
name: obsidian-vault-diagnose
description: Weekly diagnostic of the Obsidian vault. Scans recent notes, finds orphan notes, detects recurring themes, suggests wikilinks, and proposes upgrade candidates (digests → knowledge-cards, cross-domain opportunities). Read-only — writes only one report to 99-System/AI-Reports/. Trigger when user says "跑一次 diagnose", "周度诊断", "扫一下 vault", "weekly vault report", or similar. Pipeline C of the auto-growth system.
---

# Obsidian Vault Diagnose (Pipeline C)

本 skill 对 Obsidian vault 做**只读**诊断，产出一份周度报告到 `99-System/AI-Reports/YYYY-[W]WW.md`。

## Vault 路径

```
<VAULT_ROOT>/
```

## 执行流程

### Step 1 — 确定本周窗口
- 默认窗口：过去 7 天（`today - 7d` 到 `today`）
- 用户可指定："过去 14 天" / "本月"
- 计算 ISO 周号：`date +%G-W%V`

### Step 2 — 扫描输入

**只读**以下区域：

| 区域 | 筛选 | 用途 |
|---|---|---|
| `00-Inbox/` 全部子目录 | 过去 7 天新增 | 统计入口分布 |
| `Clippings/` | 过去 7 天新增 | 统计入口分布 |
| `90-Daily/` | 过去 7 天 | 理解用户本周心流 |
| `02-Areas/` `03-Resources/` `07-Knowledge/` | 最近修改 | 找孤岛 + 反复主题 |
| `05-Externalization/` | 过去 7 天 | 理解用户外化产出节奏 |
| `03-Resources/_auto-digests/` | 过去 14 天 | 为 Pipeline B 升级建议 |
| `04-Archive/` | **只在需要时 grep**，不要列目录 | 找历史呼应证据 |

优先用 `obsidian-cli` skill 读取（若不可用则 Bash `find` + `head`）。

### Step 3 — 六个分析任务

1. **Inbox 分布**：按来源（Cubox/Clippings/手写/Telegram）× area 交叉统计。一句话观察是否偏离用户声明的 focus（读 MEMORY 中 `project_active_focus.md`）。

2. **孤岛笔记清单**：在 02/03/07 下找 0 入链 + 0 出链的文件。对每条给：路径、一句话摘要（读前 200 字）、建议（归档 / 补链 / 扩写）。限 10 条。
   - **空文件处理**：若文件为空或 < 50 字（仅含 frontmatter），标记为 `[空/残片]`，建议"删除或扩写"，不纳入孤岛分析
   - **超大文件处理**：若文件 > 50KB，只读前 500 字 + 末尾 200 字做摘要

3. **反复主题**：对本周新笔记做简单关键词抽取（中文分词可粗糙），找出出现 ≥3 次的主题。

4. **建议双链**：grep vault 找"未链接但内容相关"的笔记对。硬要求：每条必须附两处具体证据片段（**各限 80 字截断**），不允许空口建议。限 5 条。

5. **升级候选（Pipeline B）**：
   - 扫 `03-Resources/_auto-digests/` 近 14 天
   - 同一 area 下被反复引的 digest → 建议升级 `tpl-知识卡片`
   - 跨 ≥2 area 共引的主题 → 建议写 `tpl-跨域联想`

6. **技能候选（Pipeline D）**：本报告第 6 章放 placeholder。若用户需要，手动触发 `obsidian-skill-harvest` skill 后将结果粘贴到此章。**不要在 diagnose 流程中自动调用 skill-harvest**。

### Step 4 — 产出报告

- 路径：`99-System/AI-Reports/YYYY-[W]WW.md`（如 `2026-W16.md`）
- 模板：复用 `50-Templates/tpl-ai-weekly-report.md` 结构
- frontmatter 必填：`type: ai-weekly-report` / `week` / `date` / `area: system-diagnosis` / `produced_by: agent` / `seci: 组合化`
- 不覆盖已存在的同名报告；若存在，附加 `-v2` / `-v3` 后缀

### Step 5 — 终端输出

- 一句话告知用户：报告路径 + 本次发现的 top 3 最值得看的条目
- 列出建议执行的下一步（最多 3 条 checkbox）

## 硬约束

1. **只读**：本 skill 禁止修改 vault 中任何已存在的笔记。只允许新建一份报告。
2. **证据链**：所有"建议双链"条目必须附真实存在的文件路径 + 内容片段。不允许凭空生成。
3. **iCloud 安全**：写入前检查目标路径是否含 `.icloud` 占位符。若是，向用户报告并停止。
4. **中文输出**：报告正文全中文（vault 主语言）。
5. **克制**：每章有条目数上限（见 Step 3）。宁可少而准，不可多而假。

## 依赖

- `obsidian-cli` skill（读取 vault）
- `obsidian-markdown` skill（解析 frontmatter）
- `obsidian-bases` skill（可选，复杂查询时）
- `50-Templates/tpl-ai-weekly-report.md`

## 验证

首次执行后用户检查：
- 孤岛笔记清单 vs Dataview `WHERE length(file.inlinks) = 0 AND length(file.outlinks) = 0` 是否吻合
- 建议双链抽 3 条，打开目标文件验证合理性
- 升级候选抽 1 条，能否说服用户真的去写
