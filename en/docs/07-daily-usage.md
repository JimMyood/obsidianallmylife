# 07 · Daily Usage Manual

> The system is built. Here's how to use it daily / weekly / monthly.

---

## 1. Daily Cadence (15 minutes)

### Morning (5 min)

Open Obsidian, create `90-Daily/YYYY-MM-DD.md` (Templater auto-applies the daily template).

In "today's focus", write 1–3 things, linked to projects under `01-Projects/`.

### Midday or evening (5–10 min)

Open Claude Code, say:

> digest 5 Cubox items

The AI will:
- Process 5 new items
- Produce some auto-digests
- Or mark them as pure-bookmark / noise
- List the results in chat

Skim the digests. If something is **especially good**, manually add a citation `[[03-Resources/_auto-digests/YYYY-MM/[agent]-xxx]]` under "today's triggers" in `90-Daily/YYYY-MM-DD.md`.

### Evening (2 min, optional)

If today had a moment worth externalizing (insight, failure, cross-domain connection), create the matching note type under `05-Externalization/` using the corresponding template.

**Key metric**: at least 3 externalizations per week. The system itself does not let the AI ghost-write externalization — that's your job.

---

## 2. Weekly Cadence (30–45 minutes)

### Monday morning (15 min)

Open Claude Code, say:

> run a diagnose

The AI generates `99-System/AI-Reports/YYYY-[W]WW.md`. Open it and read in this order:

1. **"This week's Inbox distribution"** — what have I been eating this week? Am I on a mono-diet?
2. **"Orphan notes list"** — which notes need linking / expanding / archiving?
3. **"Suggested backlinks"** — connections I missed, the AI surfaced them
4. **"Upgrade candidates"** — which digests are worth me writing into a knowledge-card by hand?
5. **"Skill candidates"** — any repeated actions this week worth turning into a skill?

### Monday midday (15–30 min): batch review + decisions

In the vault, open `03-Resources/_auto-digests/` (the past week's output) and work through the report's upgrade candidates:

1. Pick 1–2 most worthwhile → use `tpl-knowledge-card.md` to create a card under `07-Knowledge/<area>/`, **rewriting in your own words**. Cite the original digest in the "reference" field.
2. Cross-domain candidates → use `tpl-cross-domain.md` to start a piece under `05-Externalization/cross-domain/`.
3. This week's clearly low-value digests → just delete (the AI will produce more next week anyway)
4. Suggested backlinks from the report → open the corresponding files and add the `[[]]`

### Friday evening (5 min, optional)

Under `05-Externalization/decision-retro/` (or similar) write a weekly summary:

- What was the most valuable insight this week?
- What was my worst judgment?
- What do I change next week?

This is your "meta-layer externalization". Run the system long enough and these retros themselves become valuable assets.

---

## 3. Monthly Cadence (1 hour)

### Start of the month (30 min)

1. **Update `project_active_focus.md`** (memory file):
   - Which projects ended?
   - What new ones started?
   - What signals of interest this month?

2. **Run memory consolidate** (if you've installed `anthropic-skills:consolidate-memory`):
   - In chat, say: "consolidate memory"
   - The AI will tidy, merge, and remove redundancy
   - Review and confirm

3. **Dataview source review**: in the Dashboard, see which sources produce digests with low citation rates
   - Citation rate < 5% → consider closing that entry

### Mid-month (random time, 15 min)

Open `Knowledge Dashboard.md` and look at:

- `07-Knowledge/`: how many new cards this month? — measure of internalization efficiency
- `05-Externalization/`: how many new pieces this month? — measure of externalization vitality
- Citation rate of AI output — measure of system value

**Healthy benchmarks**:
- Knowledge card growth: ≥ 5 per month
- Externalization output: ≥ 3 per week
- AI digest citation rate (30 days): > 10%
- AI weekly-report deletion rate: < 30%

If any one of these falls short for 2 consecutive months → adjust (it's not the problem itself, it's a **signal**).

---

## 4. Two Traps

### Trap 1: "diligently feeding the system" syndrome

You get more excited the more you use it — clip 50 articles a day, Cubox swells to thousands of entries. Result: Pipeline A can't keep up, you can't review them, system collapses.

**Fix**:
- Filter strictly on the Cubox side. Don't keep everything.
- Check the Inbox backlog weekly — if it's over 50, **stop clipping for 3 days** and let Pipeline A digest
- The "clip impulse" itself is worth a retro — are you hoarding anxiety, or learning?

### Trap 2: "the AI said so, so I do it" syndrome

The AI weekly suggests upgrade candidates, suggests backlinks, suggests cross-domain pieces — you accept everything wholesale and become a "execute AI instructions" tool.

**Fix**:
- The AI's suggestions are **candidates**, not TODOs
- Each "I won't do this" is as valuable as each "I'll do as the AI suggested" — both tell the system your preferences
- If 80% of the report's suggestions get rejected, the prompt needs tuning, not your willpower

---

## 5. When to Refactor the System

The system isn't set-and-forget. When these signals show up, sit down and re-examine:

- AI output deletion rate > 50% for 1 month → Pipeline A prompt needs tuning
- You haven't opened the `Knowledge Dashboard` for 1 month → the Dashboard queries are wrong, or your focus has shifted
- Zones are insufficient (e.g. you're starting a podcast and there's no `02-Areas/podcast` zone) → add a new zone + update the Areas list in memory
- You start dreading opening Obsidian → the system has become a burden instead of help — **simplify immediately** (kill pipelines, reduce entries, delete zones — anything goes)

The system is for you, not the other way around.

---

## 6. Minimum Viable Configuration (When You Want a "Lite Version")

If one day the full version feels too heavy, keep these three things and the system stays alive:

1. **Inbox → digest** (Pipeline A running, even once a week is fine)
2. **Read the weekly report once a week** (Pipeline C)
3. **One externalization template at hand** (any one — just have an externalization entry point)

These three form the minimum loop. Everything else can be turned off.

---

**Next** → [08 · FAQ and troubleshooting](08-troubleshooting.md)
