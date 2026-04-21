# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

`obsidianallmylife` is **not a software project** — it is a distributable kit for a personal-knowledge-management system built on Obsidian + Claude Code. The repo ships:

- **Documentation** (a linear MANUAL.md + 9 topic docs) in two languages (`en/` and `zh/`).
- **Obsidian templates** (Templater `.md` files) that users copy into their vault's `50-Templates/`.
- **Three Claude Code skills** in `skills/` that users copy into `~/.claude/skills/`.
- A **PDF/DOCX build script** (`scripts/build-pdf.sh`) that regenerates MANUAL.pdf/.docx from MANUAL.md.

There is no application to run, no test suite, no lint config, no package manifest. All editing work is on Markdown, Mermaid diagrams, and skill prompts.

## Common commands

```bash
# Regenerate PDF + DOCX for one language from its MANUAL.md.
# Extracts mermaid blocks → renders to PNG (mmdc) → replaces blocks → runs md-to-pdf → optional pandoc for DOCX.
./scripts/build-pdf.sh zh         # Chinese (default)
./scripts/build-pdf.sh en         # English

# Requires: node, npm, python3 (mandatory); pandoc (optional, for DOCX).
# Output: <lang>/MANUAL.pdf, <lang>/MANUAL.docx, assets/diagram-N{.<lang>}.png, build/MANUAL-<lang>-pdf.md
```

There is no separate build for docs under `en/docs/` or `zh/docs/` — those are read as Markdown directly on GitHub.

## Repository layout and the bilingual contract

```
en/   ← mirror of zh/, English
zh/   ← mirror of en/, Simplified Chinese (vault's primary language)
  README.md, MANUAL.md, MANUAL.pdf, MANUAL.docx
  docs/              9 topic docs (00..08)
  templates/         4 Obsidian Templater templates (tpl-*.md)
  memory-templates/  5 Claude Code long-term memory templates
skills/              3 Claude Code skills (SHARED across both languages)
assets/              Mermaid sources + rendered PNGs. zh files are bare (diagram-1.mmd); en files carry a language suffix (diagram-1.en.mmd).
scripts/             build-pdf.sh + pdf-style.css
```

**Bilingual mirroring rule**: `en/` and `zh/` are parallel. When a structural change lands in one (new doc, renamed section, reorganized template), apply the equivalent change to the other in the same commit. Content in `skills/` is **shared** — the prompts are written in Chinese but Claude reads them in any-language conversations (per `README.md`), so don't fork them per language.

**Diagram naming convention** (enforced by `scripts/build-pdf.sh`):
- zh diagrams: `assets/diagram-N.mmd` / `.png` (no language suffix)
- en diagrams: `assets/diagram-N.en.mmd` / `.png`
- The script filters by suffix — bare names are zh-only, and `.<2-letter-code>` suffixes are language-specific. Don't invent other suffix schemes.

## How the three skills fit together (the "big picture")

The skills in `skills/` implement **Pipelines A / C / D** of a knowledge-automation loop. Understanding the pipeline boundaries matters when editing any `SKILL.md`:

| Pipeline | Skill dir                     | Role                                                             | Writes to                                           |
| -------- | ----------------------------- | ---------------------------------------------------------------- | --------------------------------------------------- |
| A        | `obsidian-vault-digest`       | Triages Inbox raw material into structured digest notes.         | `03-Resources/_auto-digests/YYYY-MM/[agent]-*.md`   |
| C        | `obsidian-vault-diagnose`     | Read-only weekly vault audit (orphans, recurring themes, links). | `99-System/AI-Reports/YYYY-[W]WW.md` (report only)  |
| D        | `obsidian-skill-harvest`      | Scans `~/.claude/projects/**/*.jsonl` for repeat patterns.       | Nothing on disk — emits a candidate list to review. |

Pipeline B (upgrade suggestions) is **not** a standalone skill — it's section 5 inside Pipeline C's report. Don't create a fourth skill for it.

### Invariants that define the system (do not relax these when editing SKILL.md)

These are the load-bearing guarantees. If you weaken them, the system's trust story collapses:

1. **Reversible footprint.** Every AI-produced file must have an `[agent]-` filename prefix **and** `produced_by: agent` in frontmatter, and land only in `03-Resources/_auto-digests/` or `99-System/AI-Reports/`. A user must be able to delete those two folders and return to a pristine vault.
2. **Anti-fluff valve.** Pipeline A must grep the vault for ≥1 real existing note and emit it as a wikilink before writing a digest. If none found → downgrade to pure collection, emit nothing. Fabricated wikilinks are forbidden. The grep must exclude `03-Resources/` to prevent digest-to-digest self-reference loops.
3. **Pipeline C is read-only.** It may create exactly one new report; it must never modify any pre-existing note.
4. **Pipeline D never auto-creates skills.** It only proposes candidates with ≥3 real conversation excerpts as evidence; user must explicitly approve before any SKILL.md is written.
5. **AI write-zone is fixed.** `07-Knowledge/`, `05-Externalization/`, `02-Areas/`, etc. are user-only. Digests never go there.

The SECI division of labor is the reason: AI handles **Combination** only; Internalization (knowledge-cards) and Externalization (cross-domain) are user-owned.

### The `<VAULT_ROOT>` placeholder is intentional

`skills/*/SKILL.md` contains `<VAULT_ROOT>` as a literal placeholder. Users substitute it during install (see `en/docs/04-pipelines.md` §2.2). **Do not** replace it with a concrete path or environment variable in the committed skills.

### Templates are the schema

Skills emit content whose shape is dictated by `en/templates/tpl-*.md` / `zh/templates/tpl-*.md`. Frontmatter fields referenced by SKILL.md (e.g. `type: auto-digest`, `area:`, `produced_by: agent`, `seci: Combination` / `组合化`) must stay in lockstep with the templates. When changing one, change the other. The four templates are `tpl-auto-digest`, `tpl-ai-weekly-report`, `tpl-knowledge-card`, `tpl-cross-domain`.

## Conventions when editing docs

- **MANUAL.md is the PDF source of truth.** After edits, regenerate with `./scripts/build-pdf.sh <lang>` and commit the resulting `<lang>/MANUAL.pdf`, `<lang>/MANUAL.docx`, and any new/changed `assets/diagram-*.png` together. The README explicitly states PDFs are produced by this script.
- **Mermaid blocks in MANUAL.md are numbered positionally.** The build script replaces the Nth ` ```mermaid ` block with `assets/diagram-N{suffix}.png`. Reordering blocks renumbers the images — regenerate instead of hand-editing filenames.
- **Daily notes, clippings, and vault files referenced in docs are illustrative.** Don't try to create a real vault inside this repo; the vault lives on the end-user's machine.
- **Output language follows directory.** `en/**` is English prose; `zh/**` is Simplified Chinese. Skill prompts and skill-produced content are Chinese (the vault's primary language) — see the "中文输出" hard constraint in each `SKILL.md`.

## What `.gitignore` tells you

`build/` is a scratch directory for the PDF pipeline (build-pdf.sh writes intermediate `MANUAL-<lang>-pdf.md` there); don't commit it. `.claude/settings.local.json` is per-machine and not shared.
