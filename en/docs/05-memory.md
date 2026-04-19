# 05 · Memory: Long-Term Memory

> Let the AI remember across sessions who you are, what you're doing, and how you like to be helped — this corresponds to Hermes mechanism ②.

---

## 1. Claude Code's Memory Mechanism

Claude Code has a simple but powerful long-term memory system:

- Each project directory maps to one memory folder: `~/.claude/projects/<project-hash>/memory/`
- Inside that directory there's an index file `MEMORY.md`
- **Every time a new chat starts**, `MEMORY.md` is auto-loaded into the AI's context
- Other .md files referenced from `MEMORY.md` are loaded on demand

So you do two things: ① write the "stuff worth remembering" into separate .md files; ② hook a link to each one in `MEMORY.md`.

## 2. Four Types of Memory

| Type | What goes in | When to write | When to read |
|---|---|---|---|
| **user** | Who you are, your preferences, your background | When new info about the user comes up in chat | When the answer needs to be tailored to you |
| **feedback** | Behaviors the user has corrected | When the user says "don't do this" / "do it like this" | Recall before doing similar actions |
| **project** | Current project's goals, constraints, progress | When project milestones change | Any task involving this project |
| **reference** | Locations and structure of external resources | When you discover a new resource | When you need to look up an external resource |

This taxonomy is borrowed directly from Claude Code's official memory best practices.

## 3. Four Core Memory Files Used by This System

All templates live in [`memory-templates/`](../memory-templates/) — copy them into your own memory directory:

```bash
# Find your memory directory (Claude Code names it by hashing the "project directory")
ls ~/.claude/projects/
# Suppose one of them is called -Users-you-Documents-Work
export MEM=~/.claude/projects/-Users-you-Documents-Work/memory

# Copy the templates (run from the repo root)
cp en/memory-templates/*.md "$MEM/"

# Open MEMORY.md and edit for your situation
open "$MEM/MEMORY.md"  # macOS
```

### 3.1 project_vault_structure.md

**Purpose**: Tell the AI about your vault's zones, the SECI division of labor, and which directories the AI is allowed to write to. This is the guardrail that stops the AI from writing out of bounds.

Core template:

```markdown
**Vault path**: <absolute path to your vault>

**Directory semantics**: (paste the table from 02-vault-structure.md)

**AI write permissions**:
- ✅ Allowed to write: `03-Resources/_auto-digests/` / `99-System/AI-Reports/`
- ✅ Allowed to modify frontmatter `status`: Inbox raw-material pool
- 🚫 No writes: `02-Areas/` / `05-Externalization/` / `07-Knowledge/`
- 🚫 No edits to: the body of any user-existing note
- 🚫 No scanning: `04-Archive/` (only grep when truly necessary)

**Reversible footprint convention**: filename `[agent]-` prefix + frontmatter `produced_by: agent`
**Anti-fluff valve**: every auto-digest must contain ≥1 real wikilink
```

### 3.2 project_active_focus.md

**Purpose**: Tell the AI what you're busy with this month, what you're learning. Update once a month.

Core template:

```markdown
**Update cadence**: first Monday of each month.

**Current as of 2026-04**:
- Main domain: <list 2–3>
- Skills being deepened: <list 2–3>
- Active projects:
  - Project A (deadline)
  - Project B
- Signals of interest this month: <what you're reading / thinking about lately>
```

### 3.3 user_seci_style.md

**Purpose**: Tell the AI your thinking style and what you expect from it. Write it once, applies long-term.

Core template:

```markdown
**My SECI style**:
- I value Externalization (going from intuition to language)
- Knowledge cards must be in my own words — copy-paste is forbidden
- I love cross-domain associations
- I do NOT want the AI to ghost-write Externalization or Internalization for me

**What I expect from the AI**:
- Like "a diligent intern + an observer with taste"
- Filter noise, surface relevance, leave the "thinking" to me
- No fluff, no fake insights

**Communication preferences**: <Chinese / English, terse / detailed, blunt / Socratic>
```

### 3.4 reference_obsidian_paths.md

**Purpose**: Tell the AI all the key paths — vault / skills / memory / chat history — so you don't have to re-explain every chat.

Core template:

```markdown
**Obsidian vault**: <absolute path>
- Dashboard: <path>/Knowledge Dashboard.md
- Templates: <path>/50-Templates/
- AI output zones: <path>/03-Resources/_auto-digests/, <path>/99-System/AI-Reports/
- Raw-material pools: <path>/00-Inbox/Cubox/, <path>/Clippings/, <path>/00-Inbox/_from-telegram/

**Claude Code**:
- Skills directory: ~/.claude/skills/
- This project's memory: ~/.claude/projects/<hash>/memory/
- Chat history (Pipeline D scan target): ~/.claude/projects/<hash>/*.jsonl

**Dataview query conventions**:
- AI output: `WHERE produced_by = "agent"`
- Orphans: `WHERE length(file.outlinks) = 0 AND length(file.inlinks) = 0`

**Trigger entry points**:
- Weekly report: "run a diagnose"
- Inbox digestion: "digest N items"
- Skill harvest: "skill harvest"
```

## 4. The MEMORY.md Index

`MEMORY.md` is the table of contents — one line per memory:

```markdown
# Memory Index

- [User's language and feedback style preferences](user_language_and_style.md) — Chinese / Socratic
- [User's SECI cadence and output style](user_seci_style.md) — believes in Externalization, writes Internalization by hand
- [Vault structure and AI boundaries](project_vault_structure.md) — zones, SECI labor split, AI permissions (core)
- [Current monthly focus areas](project_active_focus.md) — what's busy this month
- [Obsidian-related paths](reference_obsidian_paths.md) — path quick-reference
```

**Rules**:
- One sentence of "hook" after each link (helps the AI quickly judge relevance)
- Total length < 200 lines (Claude Code truncates beyond 200)
- Cluster by type (user together, project together)

## 5. When to Update Memory

### Real-time (triggered during chat)

- User says "remember this..." → immediately classify (user/feedback/project/reference) and write to the matching file
- User corrects AI behavior → update `feedback_*.md`
- Project milestone changes (kickoff / wrap / milestone) → update `project_active_focus.md`

### Periodic (auto or manual)

- **First Monday of every month**: run `anthropic-skills:consolidate-memory` (if you have the official Anthropic skill pack installed) to auto-tidy redundancy and merge similar entries
- **While reading the weekly report on Monday**: check whether `project_active_focus.md` is still accurate

## 6. What Memory Is NOT

**Don't** put these into Memory:

- Code conventions, project structure (these can be read from the vault or the code)
- One-off details from a chat (unless they establish a long-term preference)
- Any fact you can find via `git log` / `grep`

**Do** put these into Memory:

- Who you are, what you do (durably true)
- Behaviors you've corrected (avoid repeating mistakes)
- The "why" of a project (code only tells you the what)
- Locations of external resources (saves asking again)

## 7. Memory Health Check

Once a month, open `MEMORY.md` and ask yourself:

- Any duplicated entries?
- Any stale "current state" descriptions (e.g. a project that already wrapped)?
- Has the AI been repeatedly asking "who are you / what are you doing" on the same topic recently? If so, the relevant memory is probably missing

---

**Next** → [06 · Multi-entry expansion](06-multi-entry.md)
