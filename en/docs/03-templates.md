# 03 · Template System

> Four core templates, one for each of the four SECI products. Drop them into your `50-Templates/`, configure Templater, and you're set.

---

## 1. Roles of the four templates

| Template | Purpose | Who uses it |
|---|---|---|
| `tpl-auto-digest.md` | Format for AI's Inbox digests | **AI** (Pipeline A) |
| `tpl-knowledge-card.md` | Knowledge card you write after internalizing | **You** (manual) |
| `tpl-cross-domain.md` | Cross-domain links (two or more areas colliding) | **You** (manual, AI only suggests) |
| `tpl-ai-weekly-report.md` | Weekly diagnosis report format | **AI** (Pipeline C) |

**Permission boundary (extremely important)**:

- AI **can only write** files produced from `tpl-auto-digest.md` and `tpl-ai-weekly-report.md`
- The other two (`tpl-knowledge-card.md`, `tpl-cross-domain.md`) **can only be created manually by you**—AI can "suggest you write one with this template," but never ghost-write

---

## 2. Full text of the four templates

Copy them straight from the [`templates/`](../templates/) directory in this repo. Below is an explanation of each.

### 2.1 tpl-auto-digest.md

**SECI stage**: Combination (recombining existing information)

```yaml
---
type: auto-digest
date: <% tp.date.now("YYYY-MM-DD") %>
area: <!-- required: pick one from your Area list -->
source: <!-- required: original URL -->
source_type: <!-- tweet / article / podcast / paper / xhs-post / wechat-article -->
author: <!-- original author handle or name -->
produced_by: agent          # ← key field: marks AI output
seci: Combination
tags:
  - auto-digest
  - resource
---

# <!-- title, distilled from the original by the agent -->

## Original link

## Why it's worth reading (1-2 sentences)
<!-- agent's call: why is this information valuable to your Area? -->

## Highlights summary (3-5 bullets)
- 
- 

## Questions related to me
<!-- agent prompts: what questions does this trigger that you could think through in 05-Externalization? -->

## Possible externalization directions
<!-- agent will write specific wikilink suggestions here.
     This is the "anti-fluff valve" landing—must be real existing notes -->

---
<!-- agent processing log -->
<!-- fetch time / classification basis / relevance score -->
```

**frontmatter field walkthrough**:

- `produced_by: agent` —— lets Dataview filter for AI output (reversible footprint)
- `seci: Combination` —— explicitly marks this as a Combination product, not Externalization/Internalization
- `area` —— lets Dataview group by area
- `source_type` —— lets you slice by source (which sources are most valuable)

### 2.2 tpl-knowledge-card.md

**SECI stage**: Internalization (rewriting explicit knowledge in your own words)

```yaml
---
type: wiki
date: <% tp.date.now("YYYY-MM-DD") %>
area: "[[Related Area]]"
tags: []
---

# <% tp.file.cursor(1) %>

## Definition
<!-- one-sentence definition, must be understandable standalone -->

## Key points
- 
- 

## Examples
<!-- specific, vivid, imaginable -->

## Related concepts
- [[]]

## References
<!-- source: book / course / conversation / practice -->
```

**Core constraint (you set this for yourself)**:

- Every knowledge-card must be written **in your own words**
- No copy-paste from the original beyond 15 characters
- "Related concepts" needs at least 1 wikilink
- If you can't write it in your own words → you haven't internalized it yet, drop the card and go re-read

### 2.3 tpl-cross-domain.md

**SECI stage**: Externalization (turning tacit links into explicit ones)

```yaml
---
type: cross-domain
date: <% tp.date.now("YYYY-MM-DD") %>
domains: []
tags:
  - externalization
  - insight
seci: Externalization
---

# Link: <% tp.file.cursor(1) %>

## Trigger context
<!-- what was I doing when this hit me -->

## The link itself
<!-- write it down, no matter how rough -->

## Areas connected
- **Area A**:
- **Area B**:
- **Connection point**:

## Where can this idea go?
<!-- could it be a paper? content? could it improve a workflow? or just fun? -->
```

**Why AI doesn't ghost-write this**: cross-domain links are essentially **the externalization of intuition**. AI can spot that "A and B do have something in common," but **why you thought of them at this moment** is your private experience. AI ghost-writing this is forging thought.

### 2.4 tpl-ai-weekly-report.md

The template AI uses for the weekly report. Details in [04 · Three Pipelines Deployment](04-pipelines.md) and the [`templates/`](../templates/) directory.

---

## 3. Wire the templates into Templater

1. Copy the four .md files from [`templates/`](../templates/) into your vault's `50-Templates/` directory
2. Obsidian → Settings → Templater
3. Set **Template folder location** to `50-Templates`
4. Check **Trigger Templater on new file creation**
5. (Advanced) in **Folder Templates** you can set default templates per directory:
   - `05-Externalization/cross-domain/` → `tpl-cross-domain`
   - `07-Knowledge/` → `tpl-knowledge-card`
   - `99-System/AI-Reports/` → `tpl-ai-weekly-report` (so AI inherits the format when it creates a new weekly report)

---

## 4. Customize the area list to your domains

Open `tpl-auto-digest.md`. The `area` field comment says "pick one from your Area list." Change it to your own domains, e.g.:

```yaml
area: <!-- required: programming / photography / writing / fitness / investing / ... -->
```

Same for `source_type`:

```yaml
source_type: <!-- tweet / article / podcast / paper / book / newsletter -->
```

These lists are what Pipeline A consults during triage.

---

## 5. Don't randomly add fields

Template frontmatter is the **contract** with Pipelines / Dataview. The following fields **must not be renamed**:

- `type` (the type identifier shared across all templates)
- `produced_by` (distinguishes AI from you)
- `date`
- `tags`

You **can add fields** (like `difficulty`, `project`), but don't **delete or rename** the ones above.

---

**Next** → [04 · Three Pipelines Deployment](04-pipelines.md)
