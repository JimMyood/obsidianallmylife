---
name: Obsidian vault structure and AI boundaries
description: vault partition semantics, SECI division of labor, AI write/read/forbidden scope (guardrails)
type: project
---

**Vault path**: `<VAULT_ROOT>`

**Directory semantics (PARA+ variant)**:
- `00-Inbox/` — undigested raw material (Cubox subdirectory / Clippings sits at vault root / `_from-telegram/` / `_processed/`)
- `01-Projects/` — ongoing projects
- `02-Areas/` — long-term area knowledge (each Area has a README as hub)
- `03-Resources/` — references (root for user writing + `_auto-digests/` for AI writing)
- `04-Archive/` — historical archive
- `05-Externalization/` — **externalization output**, written by user personally
- `06-Research/` — topics under active research
- `07-Knowledge/` — internalized knowledge cards (user writes in own words)
- `08-Plans/` — action plans
- `50-Templates/` — Templater templates
- `90-Daily/` — daily notes
- `99-System/` — system docs + `AI-Reports/`
- `Attachments/` — attachments
- `Clippings/` — Obsidian official Web Clipper output

**SECI role division (no crossing the line)**:
| SECI Stage | Owner | Output |
|---|---|---|
| Combination | AI | `auto-digest` (03-Resources/_auto-digests/) |
| Internalization | User | `knowledge-card` (07-Knowledge) |
| Externalization | User (AI only suggests) | `cross-domain` etc. (05-Externalization) |

**AI write permissions** (strict):
- Allowed to write: `03-Resources/_auto-digests/` / `99-System/AI-Reports/` / `00-Inbox/_from-telegram/` / `00-Inbox/_processed/`
- Allowed to read + only modify the frontmatter `status` field: `00-Inbox/Cubox/` / `Clippings/` / `00-Inbox/_from-telegram/` raw material
- **Forbidden** to write: `02-Areas/` / `05-Externalization/` / `07-Knowledge/` / `01-Projects/` / `Knowledge Dashboard.md`
- **Forbidden** to modify: the body of any user-existing note (except the status field exception above)
- **Forbidden** to scan: `04-Archive/` (only allowed to grep for evidence when necessary, never list directory or write)

**Reversible footprint convention**: AI-produced filenames carry the `[agent]-` prefix + frontmatter `produced_by: agent`.

**Anti-fluff valve**: AI-produced auto-digests must contain ≥1 real existing-note wikilink. Can't find one → degrade to plain bookmark, no digest produced.

**Why**: strict partitioning + prefix + reversibility rules are the trust foundation of the system — once AI runs amok and pollutes the vault, the user's trust collapses instantly.

**How to apply**: any operation involving vault modification — first confirm the target path is on the "allowed to write" list; when new areas/partitions are involved, ask the user first, never expand on your own.
