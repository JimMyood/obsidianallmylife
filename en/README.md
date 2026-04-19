# obsidianallmylife

> Let your Obsidian second brain **grow itself**.
> A self-growing system based on Claude Code + Obsidian, inspired by the Hermes Agent ideas.

---

## What this is

A directly applicable personal knowledge management automation kit:

- **AI digests your Inbox for you**: material thrown in via Cubox / Web Clipper / Telegram gets distilled daily into structured notes by AI, with wikilinks built between them
- **AI runs your weekly diagnosis**: every week it auto-scans the vault and tells you which notes have become orphans, which themes keep recurring, which deserve to be upgraded into formal knowledge cards
- **AI doesn't think for you**: the system has hard constraints — AI only does "Combination" (information recombination); "Internalization" (writing in your own words) and "Externalization" (cross-domain synthesis) are forever yours
- **Reversible footprint**: every line AI writes carries a prefix + frontmatter marker, recognizable at a glance and deletable in one keystroke. You always hold the steering wheel

Inspired by: the four mechanisms of [NousResearch Hermes Agent](https://hermes-agent.nousresearch.com/) (skill auto-generation / long-term memory / multi-entry / data sovereignty), but **without deploying Hermes itself** — everything embedded into the native capabilities of Claude Code + Obsidian.

## What problems it solves

- Your Obsidian has become a **collection dump**, the Inbox never gets digested
- You clip fifty articles a day, and three months later not one has been revisited
- No wikilinks between notes, the vault is a pile, not a graph
- You want to build knowledge cards but can't keep the habit
- You've tried AI but it either doesn't understand your structure or makes things up and pollutes the vault

## Quick start (5 steps · ~30 min)

1. Install [Obsidian](https://obsidian.md) and [Claude Code](https://claude.com/claude-code)
2. Clone this repo
3. Build the vault directory per [docs/02-vault-structure.md](docs/02-vault-structure.md)
4. Copy the templates from [templates/](templates/) into your vault's `50-Templates/`
5. Copy the three skills from [skills/](../skills/) into `~/.claude/skills/`
6. In a Claude Code conversation, say: "run a diagnose"

10-second sanity check: `~/.claude/skills/obsidian-vault-diagnose/SKILL.md` exists → skill is in place.

## Full manual (recommended)

- 📖 **[`MANUAL.md`](MANUAL.md)** — A linear tutorial, from zero to system running, ~45-60 min. Beginners can follow, veterans can apply directly
- 📄 **[`MANUAL.pdf`](MANUAL.pdf)** — Illustrated PDF (20 pages, 2.6MB), good for printing or tablet reading
- 📝 **[`MANUAL.docx`](MANUAL.docx)** — Editable Word version, easy to fork into your own style and redistribute
- 🔁 **[`scripts/build-pdf.sh`](../scripts/build-pdf.sh)** — PDF is generated from MANUAL.md; after editing content, run the script once to sync (from the repo root: `./scripts/build-pdf.sh en`)

<!-- MANUAL.pdf and MANUAL.docx are produced by ./scripts/build-pdf.sh en at the repo root -->

## Full architecture

```mermaid
flowchart LR
    %% ── Entry layer ──
    subgraph SRC["📥 Multi-entry · Hermes mechanism ③"]
        direction TB
        S1[Cubox]
        S2[Web Clipper]
        S3[Telegram]
        S4[Direct conversation]
    end

    %% ── Raw-material pool ──
    subgraph INB["🗂️ Raw-material pool (vault)"]
        direction TB
        I1["00-Inbox/Cubox/"]
        I2["Clippings/"]
        I3["_from-telegram/"]
    end

    %% ── AI processing ──
    subgraph AI["🤖 AI processing · three Pipelines"]
        direction TB
        PA["<b>Pipeline A</b><br/>obsidian-vault-digest<br/>Inbox digestion"]
        PC["<b>Pipeline C</b><br/>obsidian-vault-diagnose<br/>weekly diagnosis (read-only)"]
        PD["<b>Pipeline D</b><br/>obsidian-skill-harvest<br/>skill harvest · Hermes ①"]
    end

    %% ── AI output zone ──
    subgraph OUT["🔒 AI output zone · reversible footprint"]
        direction TB
        O1["03-Resources/_auto-digests/<br/>[agent]-*.md<br/>produced_by: agent"]
        O2["99-System/AI-Reports/<br/>weekly report"]
        O3["~/.claude/skills/<br/>user-approved new skills"]
    end

    %% ── User zone ──
    subgraph USR["👤 User zone · AI no-go"]
        direction TB
        U1["07-Knowledge/<br/>knowledge-card<br/>SECI: Internalization"]
        U2["05-Externalization/<br/>cross-domain<br/>SECI: Externalization"]
    end

    %% ── Memory ──
    MEM[("🧠 Memory layer · Hermes mechanism ②<br/>~/.claude/.../memory/<br/>user · project · feedback · reference")]

    %% ── Edges ──
    S1 --> I1
    S2 --> I2
    S3 --> I3
    S4 -.-> INB

    INB --> PA
    PA -->|"anti-fluff valve:<br/>≥1 real wikilink"| O1

    V[(whole Vault<br/>read-only scan)] --> PC
    PC --> O2

    H[(conversation history<br/>jsonl)] --> PD
    PD -.->|"after user approval"| O3

    O1 -.->|"👆 manual upgrade<br/>(hard constraint)"| U1
    O2 -.->|"👆 manual trigger"| U2

    MEM -.->|cross-session load| PA
    MEM -.->|cross-session load| PC
    MEM -.->|cross-session load| PD

    %% ── Styles ──
    classDef aiBox fill:#e3f2fd,stroke:#1976d2,stroke-width:2px
    classDef userBox fill:#fff3e0,stroke:#f57c00,stroke-width:2px
    classDef memBox fill:#f3e5f5,stroke:#7b1fa2,stroke-width:2px
    classDef poolBox fill:#f5f5f5,stroke:#616161
    class OUT,AI aiBox
    class USR userBox
    class MEM memBox
    class INB,SRC poolBox
```

**SECI division of labor**:

| SECI stage | Who does it | Output |
|---|---|---|
| Combination (information recombination) | **AI** | `auto-digest` |
| Internalization (in your own words) | **You** | `knowledge-card` |
| Externalization (cross-domain synthesis) | **You** (AI only suggests) | `cross-domain` |

## Doc index

| Doc | Who you are → start here |
|---|---|
| [00 · Philosophy and Design](docs/00-philosophy-and-design.md) | "I want to understand why it's designed this way first" |
| [01 · Environment Setup](docs/01-environment-setup.md) | Beginner's first step (install Obsidian / Claude Code / plugins) |
| [02 · Vault Structure](docs/02-vault-structure.md) | Build a new vault from scratch, or refactor an old vault into this structure |
| [03 · Template System](docs/03-templates.md) | Frontmatter and usage of the four core templates |
| [04 · Three-Pipeline Deployment](docs/04-pipelines.md) | How to install + tune + verify the three skills |
| [05 · Memory Long-term Memory](docs/05-memory.md) | Make AI understand you better over time |
| [06 · Multi-entry Expansion](docs/06-multi-entry.md) | Telegram / X / RSS integration |
| [07 · Daily Usage Manual](docs/07-daily-usage.md) | How to use it daily / weekly / monthly |
| [08 · FAQ and Troubleshooting](docs/08-troubleshooting.md) | What to do when things break |

## Repo structure

```
obsidianallmylife/
├── README.md                  # bilingual landing page (with EN/CN links)
├── en/                        # ← you are here
│   ├── README.md              # this file
│   ├── MANUAL.md / .pdf / .docx
│   ├── docs/                  # full English docs (9 files)
│   ├── templates/             # 4 Obsidian templates (Templater format)
│   └── memory-templates/      # 4 Claude Code long-term memory templates
├── zh/                        # Chinese version (translated mirror of en/)
├── skills/                    # 3 Claude Code skills (shared, prompts in Chinese, Claude runs both languages)
│   ├── obsidian-vault-diagnose/   # Pipeline C weekly diagnosis
│   ├── obsidian-vault-digest/     # Pipeline A Inbox digestion
│   └── obsidian-skill-harvest/    # Pipeline D skill harvest
├── assets/                    # shared diagrams
├── scripts/                   # PDF build script
└── LICENSE                    # MIT
```

## Two core hard constraints

1. **Reversible footprint**: every file AI produces carries the `[agent]-` prefix + `produced_by: agent`, written only into the two quarantine zones `_auto-digests/` and `AI-Reports/`. Delete those two folders and the vault is untouched.
2. **Anti-fluff valve**: every auto-digest must contain ≥1 real existing wikilink; if none can be found, no output, killing AI fake-insight at the root.

> Full hard constraints (4 of them) and design philosophy in [MANUAL.md § 3.3](MANUAL.md#33-two-unshakeable-hard-constraints).

## License

MIT. Fork, modify, share your own variant — welcome.

## Acknowledgments

- [NousResearch Hermes Agent](https://hermes-agent.nousresearch.com/) — mechanism inspiration
- [Karpathy on building a personal knowledge base with LLMs](https://x.com/karpathy) — workflow inspiration
- Michael Polanyi, *The Tacit Dimension* — theoretical foundation for SECI / tacit knowledge
- Authors of the official Obsidian Web Clipper, Templater, Dataview plugins

---

*"Your vault can't think for you. But it can make your thinking path visible."*
