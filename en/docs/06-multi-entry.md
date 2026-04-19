# 06 · Multi-Entry Expansion

> Let inspiration land from anywhere — Pipeline A digests them all uniformly. Corresponds to Hermes mechanism ③.

---

## 1. Four Default Entry Points

| Entry | Lands at | Requires | Automatic? |
|---|---|---|---|
| Obsidian official Web Clipper | `Clippings/` | Browser extension (installed in chapter 01) | ✅ Yes |
| Cubox | `00-Inbox/Cubox/` | Cubox subscription + Obsidian plugin | ✅ Yes |
| Telegram | `00-Inbox/_from-telegram/` | Telegram MCP (covered in this chapter) | ✅ Yes |
| Direct chat | Manually create | Claude Code | ⚙️ Manual |

Core idea: **every entry eventually reduces to "a .md file in some directory inside the vault"**. Pipeline A only needs to scan those directories — it doesn't care where the material came from.

---

## 2. Telegram Entry (Strongly Recommended)

### 2.1 Why Telegram

- You're out and about (subway, running, just out of the shower) and an idea hits you — you don't want to open a laptop right now
- Telegram has apps on iOS / Android / desktop. One quick message → next morning a digest is sitting in the vault waiting for review
- One advantage over WhatsApp / Signal: the Telegram Bot API is mature and stable, and an MCP already exists

### 2.2 Install Telegram MCP

Claude Code's MCP marketplace has the official Telegram MCP plugin. Follow the Claude Code docs for the specifics. Core steps:

1. In Telegram, use [@BotFather](https://t.me/botfather) to create a bot and grab the token
2. Install Telegram MCP, configure the token
3. Configure an allowlist — **only your Telegram user ID can trigger it** (so randos can't message in)

### 2.3 Write a Hook: Message Lands in the Inbox

This is the key design choice. Telegram messages **must not** be treated by the AI as "executable instructions" — they're just material. So the flow is:

```
You send a Telegram message
    ↓
Telegram MCP receives it
    ↓
Claude Code saves the message as a .md file
    ↓
Saved to <VAULT>/00-Inbox/_from-telegram/YYYY-MM-DD_HH-MM.md
    ↓
Pipeline A picks it up on its next run
```

Configure a hook in `~/.claude/settings.json` (example):

```json
{
  "hooks": {
    "on-telegram-message": {
      "command": "bash",
      "args": [
        "-c",
        "echo \"$MESSAGE_TEXT\" > \"$VAULT/00-Inbox/_from-telegram/$(date +%Y-%m-%d_%H-%M).md\""
      ]
    }
  }
}
```

(Actual syntax should follow the current Claude Code hook spec — this just shows the idea.)

### 2.4 Safety Constraint (Required Reading)

**Telegram messages must not control pipelines.** Even if the message says "run a diagnose", it can **only** be saved as a .md file — it **cannot** be executed as a command.

This is the baseline defense against "send a message to make the AI delete the vault". Pipelines can **only** be triggered from inside a Claude Code chat (you, sitting at your computer).

---

## 3. Cubox Entry (Strongly Recommended)

Cubox is "a cross-platform read-later + knowledge management tool". Its value:

- WeChat, X, public accounts, Safari, Telegram all have clipping entries
- Auto-extracts main content (more accurate than Pocket/Instapaper)
- Has an official Obsidian sync plugin

### 3.1 Setup

1. Sign up at cubox.cc and install the client
2. In Obsidian's plugin store, search "Cubox" and install the official sync plugin
3. Fill in the Cubox API key (from your Cubox account settings)
4. Set the target directory to `00-Inbox/Cubox/`
5. Check "sync frontmatter", keep fields like `cubox_url`, `domain`, `tags`, `create_time`, `words_count`

Pipeline A reads these fields to decide area classification.

### 3.2 Pre-Filter on the Cubox Side

Cubox supports tag and domain filtering. Recommended:

- Tag every clipping with 1–2 internal Cubox tags (domain-level is fine, e.g. `tech`, `photo`, `business`)
- The Obsidian sync plugin can be configured to "only sync items with certain tags" — this keeps the obvious noise on Cubox out of the vault entirely

---

## 4. Other Extensible Entry Points

These aren't defaults but the architecture supports them. Same recipe: **material lands at `00-Inbox/<source-name>/`, add a line to Pipeline A's input list**.

### 4.1 RSS

- Use Obsidian's "RSS Reader" community plugin / or Feedly + Zapier
- Land at `00-Inbox/RSS/`
- Edit the `obsidian-vault-digest` skill's input list to include `00-Inbox/RSS/`

### 4.2 Email (Newsletter)

- Use Kindle or a dedicated mailbox to receive newsletters
- Wire up a shell script or IFTTT to convert emails to .md and drop them into `00-Inbox/Newsletter/`

### 4.3 Voice memo (advanced)

- macOS Shortcuts: Voice Memo → Whisper transcription → write to `00-Inbox/Voice/YYYY-MM-DD_HH-MM.md`
- Same idea for iOS Shortcuts

This pipeline is cool but a pain to build — wait until the system is stable before tinkering with it.

---

## 5. How Pipeline A Knows About New Entry Points

When you add a new entry, you need to tell `obsidian-vault-digest` which directory to scan.

Edit `~/.claude/skills/obsidian-vault-digest/SKILL.md`, find the "three raw-material pools" section, and change it to four:

```markdown
## Four Raw-Material Pools & Processing Strategy

| Pool | Path | Where the original goes after processing |
|---|---|---|
| Cubox | `00-Inbox/Cubox/**/*.md` | `status: digested` + move to `_processed/` |
| Clippings | `Clippings/**/*.md` | `status: digested` (stay in place) |
| Telegram | `00-Inbox/_from-telegram/**/*.md` | `status: digested` + move to `_processed/` |
| RSS (new) | `00-Inbox/RSS/**/*.md` | `status: digested` + move to `_processed/` |
```

Next chat, Claude Code will load the new SKILL.md and pick up the new entry automatically.

---

## 6. What If You Have Too Many Entry Points

If you turn on 7 entries at once and the Inbox gets 100 items a day, Pipeline A buckles. Two suggestions:

### 6.1 Tier by Priority

```
High-signal entries → main Inbox (auto Pipeline A daily)
  - Cubox (curated by hand)
  - Telegram (your spontaneous tosses)

Low-signal entries → separate subdirectory (manual digest / weekly batch)
  - RSS
  - Newsletter
```

### 6.2 Source Effectiveness Review

Add a query to the Dashboard:

```dataview
TABLE WITHOUT ID
  source_type AS "Source",
  length(rows) AS "Count",
  length(filter(rows, (r) => length(r.file.inlinks) > 0)) AS "Cited"
FROM "03-Resources/_auto-digests"
WHERE date >= date(today) - dur(30 days)
GROUP BY source_type
SORT length(rows) DESC
```

Sources with "0 citations" for 2 months running → kill them. This is a feedback loop on your clipping habits.

---

**Next** → [07 · Daily usage manual](07-daily-usage.md)
