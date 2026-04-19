# 00 · Philosophy & Design

> Before you touch anything, spend 10 minutes understanding "why this system looks the way it does." Once you get the design, you can make your own calls when you hit edge cases instead of being locked into the docs.

---

## 1. Starting point: why second brains die

Almost everyone who sets up Obsidian / Notion / Logseq runs into the same wall within three months:

- **Inbox keeps piling up**, you can't digest it
- **Notes don't connect to each other**, the vault is a heap, not a graph
- **You try to bring in AI**, and AI either doesn't understand your structure or scribbles nonsense that pollutes the vault

This isn't a tooling problem. It's that **there's no mechanism for the vault to grow itself**. Information comes in → no one organizes it → things get messier → you give up.

This system exists to break that loop.

---

## 2. Philosophy: the SECI knowledge conversion model

[Ikujiro Nonaka](https://en.wikipedia.org/wiki/Ikujiro_Nonaka) proposed four stages of how knowledge transforms inside an organization:

| Stage | English | Direction | Example |
|---|---|---|---|
| **Socialization** | Socialization | tacit → tacit | Apprentice learns from master, observing others |
| **Externalization** | Externalization | tacit → explicit | Writing down your intuition |
| **Combination** | Combination | explicit → explicit | Organizing existing material, summarizing, classifying |
| **Internalization** | Internalization | explicit → tacit | Reading the rules and using them in practice over and over |

Why does this matter for AI?

> **AI is good at "Combination," bad at "Externalization" and "Internalization."**

AI can take a pile of material and turn it into a structured summary (Combination), but it can't externalize your intuition into language for you, and it can't internalize rules into your body memory for you. Those are your job.

**This dividing line is the foundation of the whole system:**

```mermaid
flowchart TB
    subgraph AI_ZONE["🤖 AI's territory"]
        C["<b>Combination</b><br/>explicit → explicit<br/>Turn other people's material into summaries you can use"]
    end

    subgraph USER_ZONE["👤 Your territory (AI must not cross)"]
        S["<b>Socialization</b><br/>tacit → tacit<br/>Talk to people, observe"]
        E["<b>Externalization</b><br/>tacit → explicit<br/>Write your intuition into language"]
        I["<b>Internalization</b><br/>explicit → tacit<br/>Use the rules in practice"]
    end

    S -->|experience accumulates| E
    E -->|produces material| C
    C -->|gives you material| I
    I -->|new body memory| S

    classDef aiStyle fill:#e3f2fd,stroke:#1976d2,stroke-width:2px
    classDef userStyle fill:#fff3e0,stroke:#f57c00,stroke-width:2px
    class AI_ZONE,C aiStyle
    class USER_ZONE,S,E,I userStyle
```

| SECI stage | Who does it | AI permission |
|---|---|---|
| Socialization | You (talking to others) | not relevant |
| Combination | **AI** | can write to the isolation zone |
| Internalization (writing knowledge-card) | **You** | can suggest upgrade candidates only, never ghost-write |
| Externalization (cross-domain links) | **You** | can hint at opportunities only, never ghost-write |

---

## 3. Four mechanisms inspired by Hermes

[NousResearch's Hermes Agent](https://hermes-agent.nousresearch.com/) is a "self-growing AI agent." Its four mechanisms are worth borrowing, but this system **does not deploy Hermes itself**—instead it transplants the mechanisms onto Obsidian + Claude Code's native capabilities.

### Mechanism ①: Skills auto-generated from experience

**What Hermes does**: as the agent gets used, it solidifies repeated actions into skills.
**What this system does**: Pipeline D (skill-harvest) scans your conversation history with AI weekly, spots "you asked me to do X again," and suggests turning X into a Claude Code skill. **Always suggests, never auto-creates**.

### Mechanism ②: Cross-session long-term memory + user modeling

**What Hermes does**: the agent remembers "who you are, what you're doing, what your habits are."
**What this system does**: extends Claude Code's built-in `MEMORY.md` index system to 4 types (user / feedback / project / reference) + uses the `consolidate-memory` skill monthly to tidy up.

### Mechanism ③: Multiple entry points (Telegram / email / chat)

**What Hermes does**: you can feed it material from anywhere.
**What this system does**: Obsidian official Web Clipper, Cubox, Telegram MCP, direct chat—all four entry points land in `00-Inbox/` or `Clippings/`, then get unified into Pipeline A's digestion.

### Mechanism ④: Self-hosted + data sovereignty

**What Hermes does**: you deploy it yourself, data stays in.
**What this system does**: Obsidian vault is on your machine (or iCloud/Dropbox), Claude Code CLI runs locally, Memory is local. The only external dependency is the Anthropic API (just like Hermes uses some LLM API). No new SaaS.

---

## 4. Two unbreakable hard constraints

These two are the **contract** between AI and the vault. Break them and the system collapses.

### Hard constraint A: reversible footprint

> **Anything AI writes must be identifiable at a glance and deletable in one keystroke.**

How it's enforced:

- AI-produced filenames must have an `[agent]-` prefix
- frontmatter must include `produced_by: agent`
- AI can only write into the two isolation zones `_auto-digests/` and `AI-Reports/`, **never** into your Areas / Knowledge / Externalization
- Upgrades (from digest to knowledge-card) **can only be done by you, manually**

**Why**: if AI can write anywhere, two weeks later you'll open your vault and see a pile of notes you don't recognize, with no idea which are your own thoughts and which are AI's hallucinations. That's the moment the system dies—because you no longer trust it.

### Hard constraint B: anti-fluff valve

> **Before AI writes an auto-digest, it must grep the vault and find ≥1 real existing note to write in as a wikilink. If it can't find one → downgrade to pure bookmark, no digest produced.**

**Why**: AI very easily writes notes that "look insightful but are actually fluff." The only reliable way to prevent this is to **force it to wire new information into your existing knowledge network**. If it can't wire in, that means the information isn't "relevant knowledge" to you yet—it's just a "bookmark"—and not worth digesting.

This constraint has a side effect: **as your vault grows, digest quality naturally improves**. The more connections it can find, the more rooted AI's "sprouting" becomes.

---

## 5. Three layers: raw material / output / review

The whole system is really just one pipeline:

```
raw-material pool      AI processing            your review
─────────             ─────────                ─────────
Cubox                 Pipeline A               weekly report
Clippings     ──►     (digest)            ──►  (diagnose)
Telegram                                       ↓
handwritten                                    you decide:
                                               upgrade / delete / keep
```

**Raw-material pool**: `00-Inbox/` + `Clippings/`, auto-filled by plugins and MCPs
**AI processing**: Pipeline A (daily digest) + Pipeline C (weekly diagnose) + Pipeline D (weekly skill harvest)
**Your review**: spend 30 minutes a week reading the weekly report → approve upgrade candidates → bulk-clean low-value digests

---

## 6. Why this design is reusable

This system has no domain-specific assumptions. It only requires:

1. You use Obsidian (or any file-based note system)
2. You use Claude Code (or any AI CLI that runs skills)
3. You accept SECI's division-of-labor philosophy (AI doesn't think for you)

Section names (like `02-Areas`), template names (like `tpl-auto-digest`), area lists (photography / video / ...)—you can change all of these to fit your habits. But the **three Pipelines, four Memory types, two hard constraints** are the system's skeleton. Change those and it's not this system anymore.

---

## 7. Who this system isn't for

Honestly, this system isn't for:

- **People who just want "faster search"**: Notion AI or Obsidian's built-in Smart Connections will get you more for less effort
- **People who won't read the weekly report**: without the review loop the system dies in 2 weeks
- **People who want AI to ghost-write insights**: the system is designed not to do that
- **People with 10,000+ historical notes in their vault**: Pipelines have heavy overhead at that scale, you'll need to tune (see [08 Troubleshooting](08-troubleshooting.md))

Signs this is for you:

- You clip a lot and can't keep up
- You want Obsidian to actually "grow," not just be a warehouse
- You're willing to spend 30 minutes a week reviewing in exchange for a system that runs itself
- You both expect things from AI and stay wary of it (this is good—the system is built for exactly that mindset)

---

**Next** → [01 · Environment Setup](01-environment-setup.md)
