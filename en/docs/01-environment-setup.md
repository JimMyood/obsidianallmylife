# 01 · Environment Setup

> Aimed at complete beginners who've never touched Obsidian / Claude Code.
> Follow in order, takes 30-45 minutes.

---

## Overview

You need to install 5 things:

| # | Tool | What it does | Required? |
|---|---|---|---|
| 1 | **Obsidian** | The note-taking app | required |
| 2 | **Claude Code** | The CLI that runs AI skills | required |
| 3 | Obsidian plugin: **Templater** | Lets templates fill in dynamic values like dates | required |
| 4 | Obsidian plugin: **Dataview** | Lets your Dashboard query dynamically | required |
| 5 | Obsidian plugin: **Web Clipper** (official) | Web clippings go straight into the vault | strongly recommended |

Optional bonuses: **Cubox** (cross-platform clipping) / **Obsidian CLI** (operate the vault from the command line) / **Telegram MCP** (toss ideas in from anywhere)—covered in [06 · Multi-entry Extensions](06-multi-entry.md).

---

## Step 1: install Obsidian

### macOS / Windows / Linux
Visit https://obsidian.md/download and grab the right build.

### iPad / iPhone / Android
Search "Obsidian" in your app store.

**On first launch**:

- Pick "Create new vault"
- Give it a name (English is recommended, like `MyVault`, to avoid Chinese-path landmines)
- Storage location:
  - **Recommended: iCloud Drive** (macOS/iOS users, free multi-device sync)
  - Or Dropbox / Google Drive / local
  - ⚠️ **Don't** dump it directly on the desktop or in Downloads—too easy to delete by accident

Remember the vault's **absolute path**—every config later will need it. For example macOS + iCloud:
```
/Users/YOUR_NAME/Library/Mobile Documents/iCloud~md~obsidian/Documents/MyVault/
```

---

## Step 2: install Claude Code

Visit https://claude.com/claude-code and follow the instructions to install the CLI.

After install, verify in the terminal:
```bash
claude --version
```

First launch will ask you to log in to your Anthropic account (paid Pro / Max / API any of these work).

**Three key Claude Code directories** (this system uses them):

```
~/.claude/                              # Claude Code home
├── skills/                             # Where third-party skills land ← we install here
├── projects/                           # Conversation history (per project)
│   └── <your-project-hash>/
│       ├── memory/                     # Long-term memory ← we write here
│       │   ├── MEMORY.md               # Index
│       │   └── *.md                    # Individual memories
│       └── *.jsonl                     # Chat logs
└── settings.json                       # Global config
```

**What's a "project path"**: Claude Code treats "the directory you launched it from" as the project identity. For example if you run `claude` inside `~/Documents/Writing`, it stores memory and history under `~/.claude/projects/-Users-YOUR_NAME-Documents-Writing/` (path separators `/` get replaced with `-`).

**Recommended project location for this system**: the directory you usually work in. For me it's `~/Library/Mobile Documents/com~apple~CloudDocs/Workplace`, for you it might be `~/Documents/Work`. This directory isn't the vault itself—it's the "context for your day-to-day Claude Code conversations."

---

## Step 3: install Obsidian plugins

In Obsidian go to **Settings → Community plugins → Turn on community plugins**.

Then click **Browse** and search/install in order:

### 3.1 Templater (required)

- Search "Templater", author SilentVoid
- Install and enable
- Settings → Templater:
  - **Template folder location**: `50-Templates` (fill this in once you've built the vault structure in the next step)
  - Check "Trigger Templater on new file creation" (critical! otherwise new notes won't auto-apply templates)
  - "Folder Templates" at the bottom lets you set default templates per folder—advanced usage

### 3.2 Dataview (required)

- Search "Dataview", author Michael Brenan
- Install and enable
- Settings → Dataview:
  - Check "Enable JavaScript Queries" (advanced Dashboards need this)
  - Leave the rest at defaults

### 3.3 Web Clipper (official, strongly recommended)

The official Web Clipper is a Chrome / Firefox / Safari extension—not in the Obsidian plugin store. Visit:

https://obsidian.md/clipper

After installing the extension, configure it:

- Clip location (default save folder): pick your vault → directory `Clippings/`
- Template: pick Markdown, keep `source`, `author`, `published` in the frontmatter (Pipeline A uses these)

From now on, click the extension on any web page and the article goes straight into your vault's `Clippings/` folder.

### 3.4 Optional: Templates for Obsidian Web Clipper

In the Obsidian Web Clipper settings you can customize frontmatter. Recommended:

```yaml
---
title: "{{title}}"
source: "{{url}}"
author: "{{author}}"
published: "{{published}}"
created: "{{date}}"
type: clipping
tags: [clipping]
---
```

This way Pipeline A has all the fields it needs when it reads them.

---

## Step 4: (optional) install Cubox

If you have cross-device/cross-platform clipping needs (saving from WeChat, X, public accounts, etc.), Cubox is more powerful than Obsidian Web Clipper.

Sign up at https://cubox.pro , install the client and the browser extension.

**Key step**: configure Cubox → Obsidian sync. Cubox has an official Obsidian plugin:

In Obsidian Community plugins search "Cubox" and install. Follow the prompts to enter your Cubox API key, set the target directory to `00-Inbox/Cubox/`.

From now on Cubox bookmarks flow automatically into your vault's `00-Inbox/Cubox/`.

---

## Step 5: verify the whole environment

In the terminal:

```bash
# Verify Claude Code
claude --version

# Verify the vault path (substitute yours)
ls "your-vault-absolute-path"

# Verify the skills directory
ls ~/.claude/skills/  # if it doesn't exist: mkdir -p ~/.claude/skills/
```

In Obsidian:

- Create a new note, right-click should show Templater menu items
- In any note type ```` ```dataview ```` then a new line with `LIST`, save—you should see a list of every note in the vault

All passing → congrats, environment is ready.

---

## Common landmines

### Landmine 1: vault path contains Chinese or spaces

iCloud's default path contains spaces (`Mobile Documents`)—unavoidable (Apple's lock-in). Every skill and doc in this system uses quote-protection, but **watch out when you write your own shell commands**:

```bash
# ❌ wrong
cd /Users/YOUR_NAME/Library/Mobile Documents/...

# ✅ right
cd "/Users/YOUR_NAME/Library/Mobile Documents/..."
```

### Landmine 2: iCloud sync placeholders

Files iCloud hasn't downloaded show up as small `.icloud` placeholder files. Pipelines detect this before processing and report it. If you hit it, manually open the directory once in Finder so iCloud finishes downloading.

### Landmine 3: Claude Code can't find the skill

After installing a skill, if it doesn't trigger in conversation, restart Claude Code so it rescans `~/.claude/skills/`.

### Landmine 4: "Untitled.md" floods Obsidian

Some plugins (including Templater) create empty "Untitled.md" files when you fat-finger something. This system's Pipeline C auto-detects and suggests cleanup.

---

**Next** → [02 · Vault Structure Setup](02-vault-structure.md)
