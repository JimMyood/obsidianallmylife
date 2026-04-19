---
name: Obsidian vault 结构与 AI 边界
description: vault 分区语义、SECI 分工、AI 可写/可读/禁止的范围（护栏）
type: project
---

**Vault 路径**：`<VAULT_ROOT>`

**目录语义（PARA+ 变体）**：
- `00-Inbox/` — 未消化原料（Cubox 子目录 / Clippings 单独在 vault 根 / `_from-telegram/` / `_processed/`）
- `01-Projects/` — 进行中的项目
- `02-Areas/` — 长期领域知识（每个 Area 有 README 作枢纽）
- `03-Resources/` — 参考资料（根目录用户写 + `_auto-digests/` AI 写）
- `04-Archive/` — 历史归档
- `05-Externalization/` — **外化产出**，用户亲手写
- `06-Research/` — 正在研究的主题
- `07-Knowledge/` — 内化后的知识卡片（用户用自己的话写）
- `08-Plans/` — 行动计划
- `50-Templates/` — Templater 模板
- `90-Daily/` — 每日笔记
- `99-System/` — 系统文档 + `AI-Reports/`
- `Attachments/` — 附件
- `Clippings/` — Obsidian 官方 Web Clipper 剪藏产物

**SECI 角色分工（不可越界）**：
| SECI 阶段 | 承担方 | 产物 |
|---|---|---|
| 组合化 | AI | `auto-digest`（03-Resources/_auto-digests/） |
| 内化 | 用户 | `knowledge-card` (07-Knowledge) |
| 外化 | 用户（AI 只提示） | `cross-domain` 等 (05-Externalization) |

**AI 写入权限**（严格）：
- ✅ 允许写：`03-Resources/_auto-digests/` / `99-System/AI-Reports/` / `00-Inbox/_from-telegram/` / `00-Inbox/_processed/`
- ✅ 允许读 + 只修改 frontmatter `status` 字段：`00-Inbox/Cubox/` / `Clippings/` / `00-Inbox/_from-telegram/` 原素材
- 🚫 **禁止**写入：`02-Areas/` / `05-Externalization/` / `07-Knowledge/` / `01-Projects/` / `Knowledge Dashboard.md`
- 🚫 **禁止**修改：任何用户已存在的笔记正文（除上述 status 字段例外）
- 🚫 **禁止**扫描：`04-Archive/`（只允许必要时 grep 找证据，不列目录不写入）

**可逆痕迹约定**：AI 产出文件名含 `[agent]-` 前缀 + frontmatter `produced_by: agent`。

**防套话阀门**：AI 产出的 auto-digest 必须含 ≥1 条真实已存在的笔记 wikilink。找不到 → 降级为纯收藏，不产出 digest。

**Why**：严格的分区 + 前缀 + 可逆规则是系统的信任基础——一旦 AI 失控污染 vault，用户对系统的信任瞬间崩塌。

**How to apply**：任何涉及修改 vault 的操作，先确认目标路径在"允许写入"清单内；涉及新领域/新分区时，先问用户不要擅自扩张。
