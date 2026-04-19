# 08 · FAQ and Troubleshooting

> Organized by "symptom" — when something breaks, just Ctrl+F the keyword.

---

## Pipeline-Related

### Q: I said "run a diagnose" in the chat and nothing happened / the skill didn't fire

**Diagnose**:

1. Confirm the skill is installed in the right place:
   ```bash
   ls ~/.claude/skills/obsidian-vault-diagnose/SKILL.md
   ```
2. Confirm the SKILL.md frontmatter is intact:
   ```bash
   head -5 ~/.claude/skills/obsidian-vault-diagnose/SKILL.md
   ```
   You should see `name:` and `description:` fields.
3. Restart Claude Code.
4. Try a more explicit trigger: "invoke the obsidian-vault-diagnose skill"

### Q: The wikilinks in Pipeline A's digests are fake (point to non-existent notes)

**Cause**: The anti-fluff valve isn't working.
**Fix**:
1. Check that `obsidian-vault-digest/SKILL.md` still has the "anti-fluff valve (critical)" section and the "force grep vault" instruction
2. Re-emphasize: tell the AI "before any digest operation, you must grep the vault to verify wikilink existence — otherwise downgrade to pure bookmark"
3. If fake links keep appearing → downgrade the prompt, shrink the area list, lower the difficulty for the AI

### Q: The AI marks obviously valuable material as "noise"

**Cause**: Missing the corresponding domain in the area list.
**Fix**: Check the `area` field comment in `tpl-auto-digest.md` and add the domain.

### Q: The AI marks obvious noise as "worth processing"

**Cause**: You haven't pre-filtered on the Cubox/Web Clipper side — keeping everything.
**Fix**:
1. Tighten Cubox-side filtering (whitelist domains / filter by tag)
2. Write a feedback memory for the AI: `feedback_digest_filtering.md` saying "marketing copy / hollow opinions are always classified as noise"

---

## Vault Structure

### Q: Dataview queries don't show data

**Diagnose**:

1. Path quoted with `"`: `FROM "03-Resources"` correct, `FROM 03-Resources` wrong
2. Path case matches (macOS is case-insensitive by default but Linux is case-sensitive)
3. Field names match. E.g. query writes `WHERE type = "wiki"` but your note's frontmatter has `Type: wiki` (capitalized) → mismatch
4. Open Obsidian's Developer Console (Ctrl+Shift+I), check for Dataview errors

### Q: New notes don't auto-apply templates

**Cause**: Templater config issue.
**Diagnose**:
1. Settings → Templater → **Trigger Templater on new file creation** is checked
2. Template folder location is correct (should be `50-Templates`, no trailing `/`)
3. The template file itself doesn't have Templater syntax errors (e.g. `<% tp.date.now(...) %>` missing parens)

### Q: Knowledge Dashboard is slow to open

**Cause**: Too many Dataview queries or scope too wide (e.g. `FROM "04-Archive"` scans 693 files).
**Fix**:
1. Add `LIMIT` to every query (10 / 15 / 25)
2. High-frequency queries should use `WHERE date >= date(today) - dur(...)` to limit time range
3. Split the Dashboard into multiple sub-MOC layers

---

## Memory

### Q: New chats — the AI doesn't remember my vault structure

**Cause**: `MEMORY.md` didn't load, or `project_vault_structure.md` wasn't written.
**Diagnose**:
1. `ls ~/.claude/projects/` to find the hash directory for your project
2. Confirm `memory/MEMORY.md` exists and points to `project_vault_structure.md`
3. Is Claude Code's startup directory correct? — the launch location decides which project's memory loads

### Q: MEMORY.md keeps growing, almost at 200 lines

**Fix**:
1. Treat `MEMORY.md` as a **pure index**, one line per entry. Long content always goes into sub-files
2. Run consolidate once a month
3. Delete stale memories outright (e.g. descriptions of a wrapped project)

---

## iCloud / Sync

### Q: There are tiny `.icloud`-suffixed files in the vault and the pipeline can't read the content

**Cause**: iCloud hasn't downloaded the full file.
**Fix**:
1. Open the vault root in Finder
2. Right-click → "Download Now"
3. Or open Obsidian to trigger the download automatically

### Q: Pipeline output conflicts between two Macs

**Cause**: Machine A is processing a Cubox item while machine B's iCloud hasn't synced the "already digested" state yet.
**Fix**:
1. Only run the pipeline on **one** machine; the other is read/write-by-hand only
2. Or stagger the two machines by at least 10 minutes
3. When real conflicts happen, Obsidian creates a `conflict-` prefixed file — merge by hand

### Q: Chinese paths/filenames blow up shell commands

**Symptom**: `no such file or directory` + garbled text
**Cause**: Shell variable expansion without quoting — Chinese + spaces + special characters explode the combo.
**Fix**:
```bash
# ❌
for f in $(find 02-Areas -name "*.md"); do echo $f; done

# ✅ Use null-delimited
find 02-Areas -name "*.md" -print0 | while IFS= read -r -d '' f; do
  echo "$f"
done
```

---

## Performance

### Q: Pipeline C takes more than 5 minutes per run

**Cause**: Vault too large (> 5000 files) or grep into `04-Archive` scans too deep.
**Fix**:
1. In `obsidian-vault-diagnose/SKILL.md`, turn off Archive scanning, or restrict to `-mtime -30`
2. Restrict orphan scanning to `02-Areas` + `07-Knowledge`, skip Resources (digests there were never linked anyway)
3. Change the diagnostic window from "past 7 days" to "past 3 days"

### Q: API token consumption is too high

**Cause**: Each digest stuffs in too much raw text.
**Fix**:
1. Limit Pipeline A to at most 5–10 items per run
2. When raw text exceeds 3000 words, only read the first 1500 + last 500
3. Use Haiku to do triage, only use Sonnet/Opus for digesting 🌱 items

---

## Trust (Most Important)

### Q: I don't dare let the AI write to my vault, even with reversible footprints

**This concern is reasonable.** Suggestions:

1. First only turn on Pipeline C (read-only), run for 2–4 weeks to build trust
2. Then Pipeline A only handles 3 items per run, manual check before pushing more
3. Set a "purge day": on the 15th of each month, batch-delete all digests older than 30 days that have no inlinks
   ```bash
   find "$VAULT/03-Resources/_auto-digests" -name "*.md" -mtime +30 -exec grep -L "inlinks" {} \;
   ```
4. If you really can't stand it → turn off Pipeline A, keep only Pipeline C. That's also a healthy system.

### Q: I just discovered the AI modified a note I wrote earlier!

**This violates a hard constraint** and should never happen.
**Emergency response**:
1. Immediately disable all pipelines: `mv ~/.claude/skills/obsidian-vault-digest ~/.claude/skills/obsidian-vault-digest.disabled`
2. `git log` or iCloud version history to recover the original note
3. Check whether SKILL.md accidentally contains an instruction that lets it modify user notes
4. Rewrite the hard constraint, explicitly listing the "no-write paths" list

The reversible footprint + zone isolation design is meant to prevent exactly this — if it happened, the skill prompt has a leak; fix it before turning the pipeline back on.

---

## Still Stuck?

1. Open an Issue on this repo: https://github.com/YOUR_USERNAME/obsidianallmylife/issues
2. Include:
   - Symptom (what you did → what you expected → what actually happened)
   - The relevant SKILL.md snippet
   - Claude Code version
   - OS
3. Sanitize sensitive info (vault path, personal memory) before posting

---

**Back to [README](../README.md)** | **Doc index** [00](00-philosophy-and-design.md) · [01](01-environment-setup.md) · [02](02-vault-structure.md) · [03](03-templates.md) · [04](04-pipelines.md) · [05](05-memory.md) · [06](06-multi-entry.md) · [07](07-daily-usage.md) · 08
