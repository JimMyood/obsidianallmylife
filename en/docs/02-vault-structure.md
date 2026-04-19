# 02 · Vault Structure Setup

> This doc does two things: ① explains the "semantic contract" of each section; ② gives you mkdir commands you can copy-paste.

---

## 1. Overall design: PARA+ × SECI

This system is based on the [PARA method](https://fortelabs.com/blog/para/) (Projects / Areas / Resources / Archive) extended to add the sections needed by the SECI pipeline.

### Full section list

```
YourVault/
├── 00-Inbox/               # undigested raw-material pool (entry 1)
│   ├── Cubox/                 # Cubox plugin sync target
│   ├── _from-telegram/        # Telegram entry (optional)
│   └── _processed/            # archive of raw material AI has processed
│
├── 01-Projects/            # active projects (with clear goals and deadlines)
├── 02-Areas/               # areas of long-term responsibility (ongoing focus, no deadline)
├── 03-Resources/           # reference material
│   └── _auto-digests/         # ★ the only place AI writes digests ★
│       └── YYYY-MM/           # subdirectories by month
│
├── 04-Archive/             # archived
├── 05-Externalization/     # externalization notes you write (the SECI engine)
├── 06-Research/            # topics under active research
├── 07-Knowledge/           # knowledge cards in your own words (internalization product)
├── 08-Plans/               # action plans
│
├── 50-Templates/           # Templater templates
├── 90-Daily/               # daily notes
├── 99-System/              # system docs + AI output
│   ├── AI-Reports/            # ★ the only place AI writes weekly reports ★
│   ├── Bases/                 # Dataview / Bases query files (optional)
│   └── Docs/                  # your own system docs (optional)
│
├── Attachments/            # images, PDFs, other attachments
├── Clippings/              # Obsidian official Web Clipper target (entry 2)
└── Knowledge Dashboard.md  # main MOC entry
```

### Semantic contract for each section

| Section | What **should** be in it | What **shouldn't** be in it |
|---|---|---|
| `00-Inbox/` | Undigested raw material from outside | Notes you wrote, content you've already organized |
| `01-Projects/` | Projects with clear goals and deadlines | Long-term areas (those go in Areas) |
| `02-Areas/` | Long-term focus area MOCs and handbooks | Temporarily collected material |
| `03-Resources/` | Reference material (other people's knowledge) | Your own thoughts and summaries |
| `03-Resources/_auto-digests/` | **AI-produced digests** | Notes you wrote (strictly forbidden) |
| `04-Archive/` | Finished projects / outdated notes | Things still alive |
| `05-Externalization/` | **Your own externalization output** (sparks, links, retrospectives) | Anything AI wrote (strictly forbidden) |
| `06-Research/` | Topics under research (Research Notes) | Short-term material |
| `07-Knowledge/` | Knowledge cards **in your own words** | Quotes, citations |
| `50-Templates/` | Templates (.md files with Templater placeholders) | Actual notes |
| `90-Daily/` | Daily notes | Anything else |
| `99-System/` | System metadata, AI reports, Dataview definitions | Content notes |
| `Attachments/` | Attachment binaries | .md files |
| `Clippings/` | **Raw output from Obsidian Web Clipper** | Anything you wrote |

**Key contract**: AI can only write to two locations — `03-Resources/_auto-digests/` and `99-System/AI-Reports/`. Write permission for every other directory belongs to you.

---

## 2. One-shot setup for a new vault

### Method A: build it inside Obsidian (recommended for beginners)

1. Open Obsidian → Create new vault → name and storage location set
2. Don't close Obsidian, right-click in the file pane → New folder, create one by one:

```
00-Inbox
01-Projects
02-Areas
03-Resources
04-Archive
05-Externalization
06-Research
07-Knowledge
08-Plans
50-Templates
90-Daily
99-System
Attachments
Clippings
```

3. Then go into `00-Inbox/`, `03-Resources/`, `99-System/` and create subfolders (see the command-line list below)

### Method B: build it from the command line (recommended for veterans)

In the terminal:

```bash
# cd to your vault's parent directory first, then replace MyVault with your name
export VAULT_NAME="MyVault"
mkdir -p "$VAULT_NAME"/{00-Inbox/{Cubox,_from-telegram,_processed},01-Projects,02-Areas,03-Resources/_auto-digests,04-Archive,05-Externalization,06-Research,07-Knowledge,08-Plans,50-Templates,90-Daily,99-System/{AI-Reports,Bases,Docs},Attachments,Clippings}

# Create initial README placeholders so git tracks empty directories (if your vault is a git repo)
find "$VAULT_NAME" -type d -empty -exec touch {}/.gitkeep \;

# Verify
ls -R "$VAULT_NAME" | head -30
```

Then in Obsidian "Open folder as vault" and pick this directory.

---

## 3. Convert your existing vault to this structure

If you're already using Obsidian, no need to start over. Do this in order:

### 3.1 Add the new sections first, don't touch the old content

```bash
cd "your-vault-path"
mkdir -p 00-Inbox/{Cubox,_from-telegram,_processed}
mkdir -p 03-Resources/_auto-digests
mkdir -p 99-System/AI-Reports
```

### 3.2 Map old section names to new semantics

| What you used to call it | Maps to | How |
|---|---|---|
| `Inbox/` | `00-Inbox/` | rename |
| `Projects/` or `Active/` | `01-Projects/` | rename |
| `Permanent/` or `Evergreen/` | `07-Knowledge/` | rename |
| `Fleeting/` or `Sparks/` | `05-Externalization/` | rename |
| `Reference/` or `Material/` | `03-Resources/` | rename |
| `Areas/` | `02-Areas/` | rename |
| `Archive/` | `04-Archive/` | rename |

Use Obsidian's "Rename folder" (Obsidian auto-updates every wikilink, so don't worry about broken links).

### 3.3 What to do with old notes

- **Don't bulk-move them**, let new notes flow into the new structure and old notes stay put
- The weekly diagnose will spot "active notes that aren't in the new structure" and suggest moves
- Anything untouched for 6+ months goes straight to `04-Archive/`

---

## 4. Set up the Knowledge Dashboard (MOC)

In the vault root create `Knowledge Dashboard.md` and paste this skeleton (Dataview syntax):

````markdown
---
tags:
  - dashboard
  - MOC
---

# Knowledge Dashboard

## This week's new digests (AI output)
```dataview
TABLE area AS "Area", source_type AS "Source", date AS "Date"
FROM "03-Resources/_auto-digests"
WHERE date >= date(today) - dur(7 days)
SORT date DESC
```

## Recent knowledge cards (your own writing)
```dataview
TABLE area AS "Area", date AS "Date"
FROM "07-Knowledge"
WHERE type = "wiki"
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

## Orphan notes (0 outgoing links)
```dataview
LIST
FROM "02-Areas" OR "07-Knowledge"
WHERE length(file.outlinks) = 0
LIMIT 10
```

## Active projects
```dataview
TABLE status AS "Status", due AS "Due"
FROM "01-Projects"
WHERE status = "active"
SORT due ASC
```

## AI weekly report index
![[99-System/AI-Reports/_index]]
````

After saving, switch to Preview mode—you should see several empty tables (because you haven't run any Pipeline yet). Once Pipelines run they auto-populate.

---

## 5. Customize the Area list to your domains

`02-Areas/` is the set of areas you **focus on long-term**. This decides the classification labels AI uses when digesting the Inbox.

Recommended: one subdirectory per Area + a README.md as the MOC:

```
02-Areas/
├── Photography/
│   └── README.md
├── Programming/
│   └── README.md
├── Fitness/
│   └── README.md
└── ...
```

README skeleton (paste into `02-Areas/Photography/README.md`):

```markdown
---
tags: [area, photography, MOC]
created: 2026-04-16
updated: 2026-04-16
---

# Photography

> What I focus on in this area, what I'm learning, what topics I'm currently digesting.

## Core topics
- [[Composition Basics]]
- [[The Language of Light]]
- ...

## Externalization in progress
- [[05-Externalization/Reject Diagnosis|Reject Diagnosis]]

## Related projects
- [[01-Projects/Photography Course/README|Photography Course]]
```

**Key**: the Area README is the "hub page" for this domain—it must contain wikilinks to related knowledge-cards and externalizations. If the README has no wikilinks, Pipeline C will flag it as an "orphan hub," because the hub doesn't actually connect to anything.

---

## 6. Verify the vault structure

```bash
cd "your-vault"
tree -L 2 -I 'Attachments|.obsidian|.trash' | head -40
```

You should see a clean section tree.

Open `Knowledge Dashboard.md`, switch to Preview—every Dataview query should run (no red errors), even though the tables are empty—that's correct, you haven't run any Pipeline yet.

---

**Next** → [03 · Template System](03-templates.md)
