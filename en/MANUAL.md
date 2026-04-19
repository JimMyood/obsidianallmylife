# Complete System Manual: Build Your Self-Growing Obsidian System From Scratch

> A linear tutorial. Put on headphones, read from line one to the last. If you follow along, **about 45-60 minutes** takes you from "nothing" to "system running, first weekly report out."
>
> Deep topics jump-link to dedicated docs in [`docs/`](docs/) — **you don't need to open them to read this manual**. Just follow this page top to bottom and it'll run.

---

## Table of Contents

1. [What you'll get from reading this](#1-what-youll-get-from-reading-this)
2. [Who this manual is for](#2-who-this-manual-is-for)
3. [Core idea: why it's designed this way](#3-core-idea-why-its-designed-this-way)
4. [Build it (45 minutes)](#4-build-it-45-minutes)
5. [First use (15 minutes)](#5-first-use-15-minutes)
6. [Daily usage](#6-daily-usage)
7. [Signals and tuning](#7-signals-and-tuning)
8. [What to do when things break](#8-what-to-do-when-things-break)
9. [Going further](#9-going-further)

---

## 1. What you'll get from reading this

- A working **self-growing Obsidian knowledge system**
- **AI digests Cubox / Web Clipper clips daily**, producing structured notes cross-linked with your existing notes
- **AI runs a weekly diagnosis** of vault health, telling you which notes are orphans, which themes keep recurring, which deserve to be upgraded
- **AI never crosses the line** — it only writes in its own quarantine zone, your notes are off-limits
- The system **can be copied** to others, and **can be fully shut off** with no residue

**Time cost**:
- Reading just this doc: 20 minutes
- Following along to "system running": 45-60 minutes
- Internalizing the daily rhythm: feels natural by week 2-3

---

## 2. Who this manual is for

### ✅ Read on if you're one of these

- **Knowledge management beginner**: never touched Obsidian, but want to build a second brain that survives long-term
- **Obsidian veteran**: vault has 500+ notes but turned into a dump, want AI to revive it
- **Tinkered with AI**: tried using ChatGPT to organize notes, got disappointed
- **Heavy clipper**: save dozens of articles a day, almost none ever revisited

### ❌ Skip if you're one of these

- Just want "faster search" → Notion AI or Smart Connections is a better deal
- Won't spend 30 min/week reviewing → system dies in 2 weeks
- Want AI to write opinions for you → this system **is designed not to do that**, find a different tool

---

## 3. Core idea: why it's designed this way

> 💡 Veterans can jump to [#4 Build it](#4-build-it-45-minutes). Beginners, read this section first to dodge pitfalls.

### 3.1 One-line positioning

This system lets AI **only do Combination** (recombining other people's material into summaries you can use), and **does not do Externalization or Internalization** (those two are yours). So you always hold the steering wheel.

### 3.2 SECI model (one diagram)

```mermaid
flowchart TB
    subgraph AI["🤖 AI's job"]
        C["<b>Combination</b><br/>explicit → explicit<br/>organize, summarize, classify"]
    end
    subgraph USER["👤 Your job"]
        S["<b>Socialization</b><br/>tacit → tacit<br/>talk with people"]
        E["<b>Externalization</b><br/>tacit → explicit<br/>write down intuition"]
        I["<b>Internalization</b><br/>explicit → tacit<br/>apply rules in practice"]
    end
    S --> E
    E --> C
    C --> I
    I --> S

    classDef aiStyle fill:#e3f2fd,stroke:#1976d2,stroke-width:2px
    classDef userStyle fill:#fff3e0,stroke:#f57c00,stroke-width:2px
    class AI,C aiStyle
    class USER,S,E,I userStyle
```

**One line**: AI digests other people's stuff for you; you write tacit into explicit and apply rules in practice.

> 📖 Full philosophy (Polanyi, mapping to Hermes' four mechanisms, who fits / who doesn't) → [docs/00-philosophy-and-design.md](docs/00-philosophy-and-design.md)

### 3.3 Two unshakeable hard constraints

> The system is trustworthy entirely because of these two. Break either and the system collapses.

**Hard constraint A: reversible footprint**
Every file AI writes must:
1. Have a `[agent]-` prefix in the filename
2. Have a `produced_by: agent` field in the frontmatter
3. Only be written into two quarantine folders: `03-Resources/_auto-digests/` and `99-System/AI-Reports/`

**Hard constraint B: anti-fluff valve**
Before AI produces an auto-digest, it **must** first grep the vault to find at least 1 real existing note, and write it into the output as a wikilink. If none found → degrade to "pure clip", no digest written.

> The practical upshot of these two: if one day you regret it, one line of `rm -rf 03-Resources/_auto-digests 99-System/AI-Reports` and all AI traces vanish, with your notes completely untouched.

### 3.4 Architecture overview

```mermaid
flowchart LR
    subgraph SRC["📥 Multi-entry"]
        S1[Cubox]
        S2[Web Clipper]
        S3[Telegram]
    end
    subgraph INB["🗂️ Raw-material pool"]
        I1["00-Inbox/Cubox/"]
        I2["Clippings/"]
        I3["_from-telegram/"]
    end
    subgraph AI["🤖 Three Pipelines"]
        PA["Pipeline A<br/>digest"]
        PC["Pipeline C<br/>diagnose"]
        PD["Pipeline D<br/>skill-harvest"]
    end
    subgraph OUT["🔒 AI output zone"]
        O1["_auto-digests/"]
        O2["AI-Reports/"]
    end
    subgraph USR["👤 Your zone (AI no-go)"]
        U1["07-Knowledge/"]
        U2["05-Externalization/"]
    end
    MEM[("🧠 Memory<br/>cross-session memory")]

    S1-->I1
    S2-->I2
    S3-->I3
    INB-->PA-->O1
    PC-->O2
    O1-.manual upgrade.->U1
    O2-.manual trigger.->U2
    MEM-.->AI

    classDef aiBox fill:#e3f2fd
    classDef userBox fill:#fff3e0
    class OUT,AI aiBox
    class USR userBox
```

Three things to remember:
- **Three Pipelines**: A digests Inbox, C runs weekly diagnosis, D harvests skills
- **Two output zones**: AI only writes these two folders, can't touch anything else
- **One Memory line**: AI remembers who you are across sessions

---

## 4. Build it (45 minutes)

### 4.1 Prerequisites

Before you start, you need:

- [ ] A computer that can install software (Mac / Windows / Linux all work; this manual uses Mac as the example)
- [ ] Internet
- [ ] An Anthropic account (paid Claude Pro / Max / API, any one; if you don't have one, sign up at https://claude.ai)
- [ ] A GitHub account (optional, for hosting the repo)

---

### 4.2 Step 1: Install Obsidian + Claude Code (10 min)

1. Install Obsidian: https://obsidian.md/download → create a vault (English name like `MyVault`)
2. Install Claude Code: https://claude.com/claude-code → verify with `claude --version`

**Set environment variable** (used by every later step):
```bash
# Mac + iCloud (adjust to your real path)
export VAULT="$HOME/Library/Mobile Documents/iCloud~md~obsidian/Documents/MyVault"
ls "$VAULT"   # verify
```

> ⚠️ The iCloud path contains a space — every command must use `"$VAULT"` with double quotes.
> 📖 Plugin install details, Windows/Linux path differences → [docs/01-environment-setup.md](docs/01-environment-setup.md)

---

### 4.3 Step 2: Install Obsidian plugins (10 min)

Open Obsidian → **Settings → Community plugins → Browse**:

- [ ] **Templater** (SilentVoid) → install → Template folder: `50-Templates` → check **Trigger on new file creation**
- [ ] **Dataview** (Michael Brenan) → install → check **Enable JavaScript Queries**
- [ ] **Web Clipper** (official) → https://obsidian.md/clipper → browser extension → save path: `Clippings/`

---

### 4.4 Step 3: Build vault sections (5 min)

```bash
echo "Building in: $VAULT"
mkdir -p "$VAULT"/{00-Inbox/{Cubox,_from-telegram,_processed},01-Projects,02-Areas,03-Resources/_auto-digests,04-Archive,05-Externalization,06-Research,07-Knowledge,08-Plans,50-Templates,90-Daily,99-System/{AI-Reports,Bases,Docs},Attachments,Clippings}
ls "$VAULT" | head -20   # should see 14 directories
```

**The three key zones** (just remember these three, see table for the rest):

| Zone | Who writes | Importance |
|---|---|---|
| `03-Resources/_auto-digests/` | **AI** | AI's only output zone ① |
| `99-System/AI-Reports/` | **AI** | AI's only output zone ② |
| `05-Externalization/` + `07-Knowledge/` | **You (AI no-go)** | Your thinking zone |

> 📖 Full 14-zone semantic contract + guide for refactoring an old vault → [docs/02-vault-structure.md](docs/02-vault-structure.md)

---

### 4.5 Step 4: Clone repo + copy templates + install skills (10 min)

```bash
# Clone
cd ~ && mkdir -p Projects && cd Projects
git clone https://github.com/YOUR_GITHUB_USER/obsidianallmylife.git
cd obsidianallmylife

# Copy 4 templates into the vault
cp en/templates/*.md "$VAULT/50-Templates/"

# Install 3 skills + replace path placeholders (skills/ is shared across CN/EN, at the repo root)
mkdir -p ~/.claude/skills
for s in obsidian-vault-diagnose obsidian-vault-digest obsidian-skill-harvest; do
  cp -R "skills/$s" ~/.claude/skills/
  sed -i.bak "s|<VAULT_ROOT>|$VAULT|g" ~/.claude/skills/$s/SKILL.md
  rm ~/.claude/skills/$s/SKILL.md.bak
done

# Verify
ls "$VAULT/50-Templates/" | head -5      # should see 4 tpl-*.md
grep -l "<VAULT_ROOT>" ~/.claude/skills/obsidian-*/SKILL.md 2>/dev/null && echo "⚠️ placeholders remain" || echo "✅ all replaced"
```

> 💡 Open `$VAULT/50-Templates/tpl-auto-digest.md` and change the `area` field to your own domains.
> 📖 Template field reference → [docs/03-templates.md](docs/03-templates.md); Pipeline tuning → [docs/04-pipelines.md](docs/04-pipelines.md)

---

### 4.6 Step 5: Build Memory (8 min)

Let AI remember you across sessions. **Key concept**: Claude Code uses "the directory you launch it from" as the project identity. Pick a daily working directory as the "project root":

```bash
export WORKDIR="$HOME/Documents/Work"  # change to yours
mkdir -p "$WORKDIR" && cd "$WORKDIR"
echo "exit" | claude || true           # let it initialize the project directory
cd -

# Locate the memory directory (Claude Code hashes the path)
export PROJECT_HASH=$(echo "$WORKDIR" | sed 's|/|-|g')
export MEM_DIR="$HOME/.claude/projects/$PROJECT_HASH/memory"
mkdir -p "$MEM_DIR"

# Copy templates + replace paths
cd ~/Projects/obsidianallmylife
cp en/memory-templates/*.md "$MEM_DIR/"
sed -i.bak "s|<VAULT_ROOT>|$VAULT|g" "$MEM_DIR"/{project_vault_structure,reference_obsidian_paths}.md
rm "$MEM_DIR"/*.bak

ls "$MEM_DIR"   # should see 6 .md files
```

**One you must edit by hand**: open `$MEM_DIR/project_active_focus.md` and fill in what you're working on this month (2-3 areas + active projects).

> 📖 The four memory types, when to update, consolidate → [docs/05-memory.md](docs/05-memory.md)

---

### 4.7 Step 6: Build Knowledge Dashboard (3 min)

In the vault root, create `Knowledge Dashboard.md` and paste the following skeleton (5 Dataview query blocks):

````markdown
---
tags: [dashboard, MOC]
---
# Knowledge Dashboard

## This week's AI output
```dataview
TABLE area AS "Area", source_type AS "Source", date AS "Date"
FROM "03-Resources/_auto-digests"
WHERE date >= date(today) - dur(7 days)
SORT date DESC
```

## Recent knowledge cards
```dataview
TABLE area AS "Area", date AS "Date"
FROM "07-Knowledge"
WHERE (type = "wiki" OR type = "knowledge-card")
SORT date DESC
LIMIT 15
```

## This week's externalization output
```dataview
TABLE type AS "Type", date AS "Date"
FROM "05-Externalization"
WHERE date >= date(today) - dur(7 days)
SORT date DESC
```

## Orphan notes
```dataview
LIST
FROM "02-Areas" OR "07-Knowledge"
WHERE length(file.outlinks) = 0
LIMIT 10
```

## AI weekly report index
![[99-System/AI-Reports/_index]]
````

Open in Obsidian → **Preview mode** (Cmd/Ctrl+E) → seeing empty tables = normal.

> 📖 Full Dashboard design (incl. project pipeline, SECI status, source review) → [docs/02-vault-structure.md § Knowledge Dashboard](docs/02-vault-structure.md)

---

### 4.8 ✅ Build verification checklist

Tick each one — only when all are checked is the build complete:

- [ ] `ls "$VAULT"` → 14 zone directories
- [ ] `ls "$VAULT/50-Templates/"` → 4 tpl-*.md
- [ ] `ls ~/.claude/skills/ | grep obsidian` → at least 3 skills
- [ ] `grep -l "<VAULT_ROOT>" ~/.claude/skills/obsidian-*/SKILL.md` → empty (all placeholders replaced)
- [ ] `ls "$MEM_DIR"` → 6 memory .md files
- [ ] `Knowledge Dashboard.md` Preview mode in Obsidian shows no red errors
- [ ] New notes in Obsidian get the Templater menu

All checked → environment is ready, move on to first use.

---

## 5. First use (15 minutes)

### 5.1 Run the first diagnose (Pipeline C)

1. In the terminal `cd "$WORKDIR"` (important! you must launch claude from the project directory where memory was built)
2. Run `claude`
3. Say it directly in the conversation:

   > **Run a diagnose**

4. AI should respond "Launching skill: obsidian-vault-diagnose..." and then take 3-5 minutes to scan the vault and drop a report at `$VAULT/99-System/AI-Reports/YYYY-[W]WW.md`

**If it doesn't trigger** (AI says "I don't know that skill"):

- Quit claude and restart: `exit` then `claude` again
- Confirm SKILL.md exists with complete frontmatter: `head -5 ~/.claude/skills/obsidian-vault-diagnose/SKILL.md`

**Read the report**:

Open the generated `YYYY-[W]WW.md` and focus on two sections:

1. **Orphan notes list**: if you're a **new vault**, almost everything will be flagged as orphan — that's normal
2. **Suggested wikilinks**: for a new vault this might be empty because there aren't enough notes to pair. Won't really kick in until the vault grows past 30+ notes.

**The value of running diagnose on a new vault** is really "letting you see the system actually works", not producing deep insight immediately.

---

### 5.2 Feed the first piece of raw material

Open the browser, use the Obsidian Web Clipper extension to clip **one article you want to read today**.

The file will automatically appear in `$VAULT/Clippings/`.

---

### 5.3 Run Pipeline A to digest it

Back in the claude conversation, say:

> **digest 1 Clippings**

AI will:

1. Scan `Clippings/` for files whose frontmatter doesn't have `status: digested`
2. Read the original + frontmatter
3. Triage: 🌱worth processing / 📌pure clip / 🗑️noise
4. If 🌱: grep the vault for related existing notes (might find none in a small new vault)
5. Found → produces `[agent]-xxx.md` to `03-Resources/_auto-digests/YYYY-MM/`
6. Not found → degrade to 📌pure clip (no digest produced)
7. Add `status: digested` to the original file

**Check the result**:

```bash
ls "$VAULT/03-Resources/_auto-digests/"
```

If a YYYY-MM directory exists → open the `[agent]-*.md` inside, see what the first AI output looks like.

---

### 5.4 Read the first digest

Open any `[agent]-*.md` and you should see:

```yaml
---
type: auto-digest
date: 2026-04-16
area: some area
source: original URL
produced_by: agent            # ← reversible footprint
seci: combination             # ← SECI marker
tags: [auto-digest, resource]
---

# Title

## Source link
## Why it's worth reading
## Key points
- ...

## Possible externalization directions
- Could do a tpl-cross-domain connecting [[some note]] and ...   ← must contain a real wikilink
```

**Critical check**: copy the wikilink name from "Possible externalization directions" into the Obsidian search bar and confirm the target note really exists. If it does → the anti-fluff valve is working. If it doesn't → file an Issue, the hard constraint is being violated.

---

## 6. Daily usage

> 📖 Full version with pitfall reminders, minimum config, refactor signals → [docs/07-daily-usage.md](docs/07-daily-usage.md)

### 6.1 Every day (10 min)

- **Morning, 1 min**: in Obsidian create `90-Daily/YYYY-MM-DD.md`, write today's focus, 1-3 items
- **Midday, 5 min**: in `claude` say "digest 5 items", AI handles 5 Inbox items
- **Evening, 3 min (optional)**: when inspired, use `tpl-cross-domain` or `tpl-knowledge-card` to create a note **you write yourself** (3+ externalization notes per week is a healthy signal)

### 6.2 Every week (30 min)

- **Monday morning, 15 min**: in `claude` say "run a diagnose", read the freshly produced weekly report
- **Monday midday, 15 min**: act on the report's suggestions:
  - From upgrade candidates pick 1-2 → in `07-Knowledge/` create a knowledge-card (rewrite **in your own words**, never copy-paste the original digest)
  - From cross-domain candidates pick 0-1 → in `05-Externalization/` create a cross-domain
  - Bulk-delete low-value digests (AI will produce more next week anyway)
  - Suggested wikilinks in the report → add `[[]]` to the matching note

### 6.3 Every month (1 hr)

- **Start of month, 30 min**: update `project_active_focus.md` (this month's new projects / finished projects / new focus), run a memory consolidate
- **Mid-month checkup, 15 min**: Dashboard, look at three numbers
  - New knowledge-card count (target ≥ 5)
  - New externalization count (target ≥ 12)
  - AI digest reference rate (target > 10%)

---

## 7. Signals and tuning

### 7.1 Signs the system is healthy

- You feel pulled to open the weekly report each week
- Steady ≥ 5 knowledge-cards per month
- ≥ 3 externalization notes per week
- AI digest reference rate (30 days) > 10%
- Deletion rate < 30%

### 7.2 Signs you should adjust

| Symptom | Meaning | What to do |
|---|---|---|
| digest deletion rate > 50% (2 weeks running) | AI output is too watery | Tune the prompt in `obsidian-vault-digest/SKILL.md`, tighten the "worth processing" threshold |
| Weekly report full of empty wikilink suggestions | grep evidence not triggered | Tell AI: "from now on every wikilink suggestion must include two real text snippets" |
| You haven't opened the Dashboard for 2 weeks straight | Queries may be wrong / focus has shifted | Redesign the Dashboard |
| Every conversation requires re-explaining vault structure | Memory not loaded | Check whether `$MEM_DIR/MEMORY.md` exists |

### 7.3 Signs you should shut it off

- Opening Obsidian feels stressful → **simplify immediately** (turn off a Pipeline, cut entries, drop zones — anything works)
- No digest upgraded to a knowledge-card in 3 months → Pipeline A has no personal value to you, turn it off
- Every output annoys you → shutting the whole thing off is completely OK:
  ```bash
  # Disable skill
  mv ~/.claude/skills/obsidian-vault-digest ~/.claude/skills/obsidian-vault-digest.disabled
  # Optional: wipe all AI output
  rm -rf "$VAULT/03-Resources/_auto-digests" "$VAULT/99-System/AI-Reports"
  ```
  Your notes are untouched. That's the whole point of reversible footprints.

---

## 8. What to do when things break

Indexed by symptom — Ctrl+F the keyword.

**"skill not recognized"** → restart claude; confirm `head -5 ~/.claude/skills/xxx/SKILL.md` has name and description

**"digest wikilink is fake"** → Pipeline A's anti-fluff valve failed. Check `obsidian-vault-digest/SKILL.md` for the "Step 4 anti-fluff valve" section, restore it if missing

**"AI changed my notes!"** → this **violates the hard constraint** and should not happen. Immediately `mv ~/.claude/skills/obsidian-vault-digest ~/.claude/skills/obsidian-vault-digest.disabled`, then check whether SKILL.md accidentally contains instructions allowing user-note modification

**"Dataview queries don't show up"** → are paths in double quotes (`FROM "03-Resources"`); is field casing consistent

**"new notes don't auto-template"** → Settings → Templater → Template folder location filled in correctly + Trigger Templater on new file creation checked

**"Chinese / spaces in path, shell errors"** → every shell command must wrap `"$VAULT"` in double quotes

**"iCloud sync conflicts"** → Obsidian generates `conflict-*.md` files, merge by hand; long-term, run Pipelines on only one machine

> 📖 Full troubleshooting indexed by symptom (incl. iCloud conflicts, non-ASCII paths, performance, trust) → [docs/08-troubleshooting.md](docs/08-troubleshooting.md)

---

## 9. Going further

After 2-3 stable weeks of running it, you can extend in these directions:

### 9.1 Multi-entry expansion

Let Telegram / Cubox / RSS / Newsletter all push material into the system.

- **Telegram**: dump inspiration on the fly, next day there's a digest in vault
- **Cubox**: best complement for cross-platform clipping
- **RSS**: subscribe to newsletters / blogs

See [docs/06-multi-entry.md](docs/06-multi-entry.md).

### 9.2 Scheduled tasks

Make Pipeline C run automatically Monday mornings, Pipeline A run nightly, no manual trigger.

In a claude conversation say:
> Use the schedule skill to run obsidian-vault-diagnose every Monday at 9:05 am

See [docs/04-pipelines.md](docs/04-pipelines.md) section 6.

### 9.3 Skill auto-growth (Pipeline D)

After using the system 3-4 weeks, run `skill harvest`. AI will spot "you keep asking me to do X" and suggest crystallizing X into a new skill.

See [docs/04-pipelines.md](docs/04-pipelines.md) section 5.

### 9.4 Deep customization to your style

- Change the area list (`tpl-auto-digest.md` frontmatter)
- Change zone naming (if you don't like the `02-Areas` numeric prefix style)
- Add new Pipelines (e.g. a dedicated "Xiaohongshu topic-sourcing pipeline")

See [docs/02-vault-structure.md](docs/02-vault-structure.md) section 3 "Refactor an existing vault".

---

## Appendix A: Index of dedicated docs

This manual only covers the main path. Deep documents for each step live in [docs/](docs/):

| Doc | When you need to read it |
|---|---|
| [00 · Philosophy and Design](docs/00-philosophy-and-design.md) | When you want the full "why it's designed this way" |
| [01 · Environment Setup](docs/01-environment-setup.md) | When plugin install hits details |
| [02 · Vault Structure](docs/02-vault-structure.md) | When you want to refactor an existing vault / customize zones |
| [03 · Template System](docs/03-templates.md) | When you want to change template fields, add new types |
| [04 · Pipeline Deployment](docs/04-pipelines.md) | When you want to tune prompts / set schedules / shut down a Pipeline |
| [05 · Memory Long-term Memory](docs/05-memory.md) | When you want a deep grasp of the Memory mechanism |
| [06 · Multi-entry Expansion](docs/06-multi-entry.md) | When you want to plug in a new entry (Telegram / RSS) |
| [07 · Daily Usage Manual](docs/07-daily-usage.md) | After a few weeks, when you want to optimize rhythm |
| [08 · FAQ and Troubleshooting](docs/08-troubleshooting.md) | When things break |

---

## Appendix B: One-shot replication script (reference only)

> ⚠️ The script is only a shortcut for "I've understood every step". **Don't skip understanding and just run it** — when something breaks, you won't know what went wrong.

```bash
#!/bin/bash
set -e

# === Config ===
export VAULT="$HOME/Library/Mobile Documents/iCloud~md~obsidian/Documents/MyVault"  # change this
export WORKDIR="$HOME/Documents/Work"                                                 # change this
export REPO="$HOME/Projects/obsidianallmylife"                                        # clone location

# === 1. Build vault sections ===
mkdir -p "$VAULT"/{00-Inbox/{Cubox,_from-telegram,_processed},01-Projects,02-Areas,03-Resources/_auto-digests,04-Archive,05-Externalization,06-Research,07-Knowledge,08-Plans,50-Templates,90-Daily,99-System/{AI-Reports,Bases,Docs},Attachments,Clippings}

# === 2. Make sure repo is in place ===
mkdir -p "$(dirname "$REPO")"
[ -d "$REPO" ] || git clone https://github.com/YOUR_USER/obsidianallmylife.git "$REPO"
cd "$REPO"

# === 3. Copy templates ===
cp en/templates/*.md "$VAULT/50-Templates/"

# === 4. Install skills + replace paths (skills/ is at repo root, shared CN/EN) ===
mkdir -p ~/.claude/skills
for s in obsidian-vault-diagnose obsidian-vault-digest obsidian-skill-harvest; do
  cp -R "skills/$s" ~/.claude/skills/
  sed -i.bak "s|<VAULT_ROOT>|$VAULT|g" ~/.claude/skills/$s/SKILL.md
  rm ~/.claude/skills/$s/SKILL.md.bak
done

# === 5. Build memory ===
export PROJECT_HASH=$(echo "$WORKDIR" | sed 's|/|-|g')
export MEM_DIR="$HOME/.claude/projects/$PROJECT_HASH/memory"
mkdir -p "$WORKDIR" "$MEM_DIR"
cp en/memory-templates/*.md "$MEM_DIR/"
sed -i.bak "s|<VAULT_ROOT>|$VAULT|g" "$MEM_DIR"/{project_vault_structure,reference_obsidian_paths}.md
rm "$MEM_DIR"/*.bak

echo "✅ Build complete. Two manual steps left:"
echo "   1. Open $VAULT in Obsidian, install Templater / Dataview / Web Clipper plugins"
echo "   2. Edit $MEM_DIR/project_active_focus.md to fill in this month's focus"
echo ""
echo "Then cd $WORKDIR && claude, and in the conversation say: run a diagnose"
```

---

## Appendix C: Three disciplines for keeping trust

> Stick this on the fridge.

1. **No compromise on reversible footprint**: any skill change that lets AI write into the user-note zone must be **rolled back immediately**
2. **AI doesn't ghostwrite intuition**: knowledge-card and cross-domain may only be written by you. If you catch AI ghostwriting, delete and rewrite
3. **30-min weekly review**: an unreviewed system dies. If you haven't opened the weekly report for 3 weeks running, seriously consider shutting the whole thing down

---

**End.**

After the system is up, when you hit any problem first ask: **"Which of these three disciplines did I break?"** — most issues find their root cause right there.

May your vault grow faster than you do.
