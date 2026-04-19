---
name: Obsidian vault 与相关系统的关键路径
description: vault、Claude Code skills、memory 的常用路径速查
type: reference
---

**Obsidian vault**
- 根：`<VAULT_ROOT>`
- Dashboard MOC：`<VAULT_ROOT>/Knowledge Dashboard.md`
- 模板库：`<VAULT_ROOT>/50-Templates/`
- AI 产出区：
  - `<VAULT_ROOT>/03-Resources/_auto-digests/YYYY-MM/` — auto-digest 落盘
  - `<VAULT_ROOT>/99-System/AI-Reports/` — 周度诊断报告
  - `<VAULT_ROOT>/99-System/AI-Reports/_index.md` — 报告索引与趋势
- 原料池：
  - `<VAULT_ROOT>/00-Inbox/Cubox/` — Cubox 剪藏
  - `<VAULT_ROOT>/Clippings/` — Obsidian 官方 Web Clipper
  - `<VAULT_ROOT>/00-Inbox/_from-telegram/` — Telegram 入口
  - `<VAULT_ROOT>/00-Inbox/_processed/` — 已处理归档

**Claude Code 侧**
- 自动成长系统 skill：
  - `~/.claude/skills/obsidian-vault-diagnose/` — Pipeline C（周度诊断）
  - `~/.claude/skills/obsidian-vault-digest/` — Pipeline A（Inbox → digest）
  - `~/.claude/skills/obsidian-skill-harvest/` — Pipeline D（对话 → skill 候选）
- 底层 vault 操作 skill（可选）：`obsidian-cli` / `obsidian-markdown` / `obsidian-bases`
- Memory 目录：`~/.claude/projects/<project-hash>/memory/`
- 对话历史（Pipeline D 扫描目标）：`~/.claude/projects/<project-hash>/*.jsonl`

**关键 Dataview 查询约定**
- 用户亲手写：`WHERE (produced_by != "agent" OR produced_by = null)`
- AI 代理产出：`WHERE produced_by = "agent"`
- 孤岛笔记：`WHERE length(file.inlinks) = 0 AND length(file.outlinks) = 0`
- 被真正用到：`WHERE produced_by = "agent" AND length(file.inlinks) > 0`

**触发入口**
- 周度诊断：对话中说 "跑一次 diagnose" / "周度诊断" → `obsidian-vault-diagnose` skill
- Inbox 消化：对话中说 "digest inbox" / "digest N 条" → `obsidian-vault-digest` skill
- 技能收割：对话中说 "skill harvest" / "找找能固化的技能" → `obsidian-skill-harvest` skill
- 月度 memory 整理：`anthropic-skills:consolidate-memory`
