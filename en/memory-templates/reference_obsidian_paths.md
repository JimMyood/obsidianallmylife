---
name: Key paths for Obsidian vault and related systems
description: quick lookup for common vault, Claude Code skills, and memory paths
type: reference
---

**Obsidian vault**
- Root: `<VAULT_ROOT>`
- Dashboard MOC: `<VAULT_ROOT>/Knowledge Dashboard.md`
- Template library: `<VAULT_ROOT>/50-Templates/`
- AI output zones:
  - `<VAULT_ROOT>/03-Resources/_auto-digests/YYYY-MM/` — auto-digest landing
  - `<VAULT_ROOT>/99-System/AI-Reports/` — weekly diagnosis reports
  - `<VAULT_ROOT>/99-System/AI-Reports/_index.md` — report index and trends
- Raw material pool:
  - `<VAULT_ROOT>/00-Inbox/Cubox/` — Cubox clippings
  - `<VAULT_ROOT>/Clippings/` — Obsidian official Web Clipper
  - `<VAULT_ROOT>/00-Inbox/_from-telegram/` — Telegram intake
  - `<VAULT_ROOT>/00-Inbox/_processed/` — processed archive

**Claude Code side**
- Auto-growth system skills:
  - `~/.claude/skills/obsidian-vault-diagnose/` — Pipeline C (weekly diagnosis)
  - `~/.claude/skills/obsidian-vault-digest/` — Pipeline A (Inbox → digest)
  - `~/.claude/skills/obsidian-skill-harvest/` — Pipeline D (conversation → skill candidate)
- Low-level vault operation skills (optional): `obsidian-cli` / `obsidian-markdown` / `obsidian-bases`
- Memory directory: `~/.claude/projects/<project-hash>/memory/`
- Conversation history (Pipeline D scan target): `~/.claude/projects/<project-hash>/*.jsonl`

**Key Dataview query conventions**
- User-written: `WHERE (produced_by != "agent" OR produced_by = null)`
- AI-agent produced: `WHERE produced_by = "agent"`
- Orphan notes: `WHERE length(file.inlinks) = 0 AND length(file.outlinks) = 0`
- Actually used: `WHERE produced_by = "agent" AND length(file.inlinks) > 0`

**Trigger entries**
- Weekly diagnosis: say "run a diagnose" / "weekly diagnosis" in conversation → `obsidian-vault-diagnose` skill
- Inbox digestion: say "digest inbox" / "digest N items" in conversation → `obsidian-vault-digest` skill
- Skill harvest: say "skill harvest" / "find skills worth codifying" in conversation → `obsidian-skill-harvest` skill
- Monthly memory consolidation: `anthropic-skills:consolidate-memory`
