# 04 · Deploying the Three Pipelines

> Install three Claude Code skills, configure the vault path, get them running.

---

## 1. Three Pipelines at a Glance

| Pipeline | Skill name | Input | Output | Trigger |
|---|---|---|---|---|
| **A · Inbox digestion** | `obsidian-vault-digest` | `00-Inbox/Cubox/` + `Clippings/` + `00-Inbox/_from-telegram/` | `03-Resources/_auto-digests/YYYY-MM/[agent]-*.md` | Say "digest" in the chat |
| **C · weekly diagnosis** | `obsidian-vault-diagnose` | The whole vault (read-only) | `99-System/AI-Reports/YYYY-[W]WW.md` | Say "diagnose" in the chat |
| **D · skill harvest** | `obsidian-skill-harvest` | `~/.claude/projects/.../` chat history | Candidate list (not written to disk; shown or embedded in the weekly report) | Say "skill harvest" in the chat, or auto-embedded into Pipeline C |

Pipeline B (upgrade suggestions) is not a standalone skill — it's section 5 inside the Pipeline C weekly report.

---

## 2. Install the Skills

### 2.1 Copy

```bash
# At the root of this repo
cp -R skills/obsidian-vault-diagnose ~/.claude/skills/
cp -R skills/obsidian-vault-digest ~/.claude/skills/
cp -R skills/obsidian-skill-harvest ~/.claude/skills/

# Verify
ls ~/.claude/skills/ | grep obsidian
```

You should see at least:
```
obsidian-skill-harvest
obsidian-vault-diagnose
obsidian-vault-digest
```

### 2.2 Configure the Vault Path

All three skills' SKILL.md files have a placeholder `<VAULT_ROOT>`. Replace it with your real path:

```bash
# macOS + iCloud example
export VAULT="/Users/$(whoami)/Library/Mobile Documents/iCloud~md~obsidian/Documents/MyVault"

# Linux local vault example
# export VAULT="$HOME/Obsidian/MyVault"

# Replace the placeholder in all three SKILL.md files in one shot
for s in obsidian-vault-diagnose obsidian-vault-digest obsidian-skill-harvest; do
  sed -i.bak "s|<VAULT_ROOT>|$VAULT|g" ~/.claude/skills/$s/SKILL.md
  rm ~/.claude/skills/$s/SKILL.md.bak
done

# Verify replacement
grep -l "<VAULT_ROOT>" ~/.claude/skills/obsidian-*/SKILL.md || echo "All placeholders replaced"
```

### 2.3 Restart Claude Code So It Picks Up the New Skills

Close every Claude Code session and start fresh. Then in the chat type:

```
run a diagnose
```

If you see "Launching skill: obsidian-vault-diagnose", you're good.

---

## 3. First Run of Pipeline C (Weekly Diagnosis)

In the chat, say: "run a diagnose"

The AI will:

1. Read the past 7 days of Inbox, Daily, Areas, Resources, Knowledge, Externalization
2. Find orphans, recurring themes, suggested backlinks, upgrade candidates
3. Write the report to `99-System/AI-Reports/YYYY-[W]WW.md`
4. Hand you the top 3 most worth-reading findings in the chat

**First-run verification checklist**:

- [ ] Did the report file get generated?
- [ ] Is the orphan list accurate (cross-check with Dataview `WHERE length(file.outlinks) = 0`)
- [ ] Pick 3 suggested backlinks at random — open the target file and see if they're actually relevant
- [ ] Are the "this week's Inbox distribution" numbers correct?

If everything passes, you've validated Pipeline C. **Do not turn on Pipeline A immediately** — let Pipeline C run for 1–2 weeks first to build trust in the AI's analysis quality.

---

## 4. First Run of Pipeline A (Inbox Digestion)

**Wait until Pipeline C is stable before turning this on.**

In the chat, say: "digest 3 Cubox items" (only 3, just to test the waters)

The AI will:

1. Scan `00-Inbox/Cubox/` for files that **don't** have `status: digested` in the frontmatter
2. Triage each one: 🌱 worth processing / 📌 pure bookmark / 🗑️ noise
3. For 🌱 items, grep the vault for ≥1 related existing note and produce a digest using `tpl-auto-digest`
4. Add `status: digested` to the original file and move it to `00-Inbox/_processed/`
5. List what was produced in the chat

**First-run verification**:

- [ ] Open the generated digest file — do the wikilinks under "possible externalization directions" actually exist?
- [ ] Use Obsidian's graph view to check that the new digest is connected into the graph
- [ ] Do the triage results match your gut? If the AI labeled noise as 🌱, the prompt needs tuning
- [ ] Did the original file correctly receive `status: digested`?

---

## 5. First Run of Pipeline D (Skill Harvest)

**Use the system at least 2–3 weeks before turning this on.** Too early and there isn't enough chat history.

In the chat, say: "skill harvest"

The AI will scan the `.jsonl` chat files under `~/.claude/projects/.../`, find recurring instruction patterns, and output a candidate list.

A candidate looks like this:

```
### Candidate 1: bulk-organize benchmark accounts on social platforms

**Pattern**: Over the past 14 days you asked me 5 times to "organize this account's style / content matrix / topics"

**Evidence**:
- 2026-04-03: "What are the main topics of @xxx?"
- 2026-04-08: "Analyze the content matrix of @yyy"
- ...

**If turned into a skill**: `/analyze-account <url>`
**Estimated savings**: 10 min per use × 3 times per week
**Approve?** [ ] Yes [ ] No
```

After you say "yes", the AI will help you write this new skill into `~/.claude/skills/analyze-account/`.

---

## 6. Scheduled Auto-Run (Optional, Advanced)

Early on, **trigger manually** so you build trust in the AI's output. After 3–4 weeks of stable running, consider scheduling:

Claude Code has a `schedule` skill that supports cron. In the chat, say:

> Use the schedule skill to run obsidian-vault-diagnose every Monday at 9:05 AM

The AI will set it up. Same idea for:

- Run digest daily at 23:07 (offset from the top of the hour to avoid API congestion)
- Run memory consolidate on the first Monday of each month at 9:15 AM

---

## 7. Pause/Roll Back a Pipeline

Want to pause a pipeline? Two ways:

### Option A: Disable the skill
```bash
mv ~/.claude/skills/obsidian-vault-digest ~/.claude/skills/obsidian-vault-digest.disabled
```

### Option B: Delete all AI output
```bash
cd "your-vault"
# ⚠️ Irreversible — confirm before running
rm -rf 03-Resources/_auto-digests/*
rm -rf 99-System/AI-Reports/*
```

All AI output lives in those two directories. User notes are completely untouched — that's the whole point of the "reversible footprint" design.

---

## 8. Path Parameterization (Advanced)

The skills in this repo use `<VAULT_ROOT>` as a placeholder for the vault path. You can also switch to an environment variable:

```bash
# ~/.zshrc or ~/.bashrc
export OBSIDIAN_VAULT_ROOT="/path/to/your/vault"
```

Then replace `<VAULT_ROOT>` in the skills with `$OBSIDIAN_VAULT_ROOT` and use the variable consistently in shell commands inside the skills. Cleaner for multi-machine deployment.

---

**Next** → [05 · Memory: long-term memory](05-memory.md)
