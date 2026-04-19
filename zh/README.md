# obsidianallmylife

> 让你的 Obsidian 第二大脑，**自己长大**。
> 一套借鉴 Hermes Agent 理念、基于 Claude Code + Obsidian 的"自动成长系统"。

---

## 这是什么

一套可以直接套用的个人知识管理自动化方案：

- **AI 替你消化 Inbox**：Cubox / Web Clipper / Telegram 抛进来的素材，AI 每天自动提炼成结构化笔记，并在笔记之间建立双链
- **AI 替你做周度诊断**：每周自动扫描 vault，告诉你哪些笔记变成了孤岛、哪些主题在反复出现、哪些该升级为正式知识卡
- **AI 不替你思考**：系统硬约束——AI 只做"组合化"（信息重组），"内化"（用自己的话写）和"外化"（跨域联想）永远是你自己的事
- **可逆痕迹**：AI 写的每一条都带前缀 + frontmatter 标记，一眼可识别、一键可删掉，你永远握着方向盘

灵感来源：[NousResearch Hermes Agent](https://hermes-agent.nousresearch.com/) 的四大机制（skill 自动生成 / 长期记忆 / 多入口 / 数据主权），但**不部署 Hermes 本体**——全部嵌入 Claude Code + Obsidian 的原生能力里实现。

## 它解决什么问题

- 你的 Obsidian 变成**收藏垃圾场**，Inbox 永远消化不完
- 每天剪藏五十篇，三个月后没有一条被回看
- 笔记之间没有双链，vault 是堆，不是图
- 想建知识卡片却坚持不下来
- 试过 AI，但 AI 要么不懂你的结构，要么瞎写污染 vault

## 快速开始（5 步 · 约 30 分钟）

1. 装 [Obsidian](https://obsidian.md) 和 [Claude Code](https://claude.com/claude-code)
2. Clone 本仓库
3. 按 [docs/02-vault-structure.md](docs/02-vault-structure.md) 建好 vault 目录
4. 把 [templates/](templates/) 里的模板拷进你 vault 的 `50-Templates/`
5. 把 [skills/](../skills/) 三个 skill 拷进 `~/.claude/skills/`
6. 在 Claude Code 对话里说："跑一次 diagnose"

10 秒验证：`~/.claude/skills/obsidian-vault-diagnose/SKILL.md` 存在 → skill 就位。

## 完整说明书（推荐）

- 📖 **[`MANUAL.md`](MANUAL.md)** — 一份线性教程，从零到系统跑起来，约 45-60 分钟。小白能读懂、老手能直接套用
- 📄 **[`MANUAL.pdf`](MANUAL.pdf)** — 图文并茂 PDF 版（20 页，2.6MB），适合打印或平板阅读
- 📝 **[`MANUAL.docx`](MANUAL.docx)** — 可编辑 Word 版，方便你改成自己的风格再分发
- 🔁 **[`scripts/build-pdf.sh`](../scripts/build-pdf.sh)** — PDF 自己从 MANUAL.md 生成，改完内容跑一次脚本就同步（在仓库根目录跑：`./scripts/build-pdf.sh zh`）

## 完整架构

```mermaid
flowchart LR
    %% ── 入口层 ──
    subgraph SRC["📥 多入口 · Hermes 机制③"]
        direction TB
        S1[Cubox]
        S2[Web Clipper]
        S3[Telegram]
        S4[直接对话]
    end

    %% ── 原料池 ──
    subgraph INB["🗂️ 原料池 (vault)"]
        direction TB
        I1["00-Inbox/Cubox/"]
        I2["Clippings/"]
        I3["_from-telegram/"]
    end

    %% ── AI 加工 ──
    subgraph AI["🤖 AI 加工 · 三条 Pipeline"]
        direction TB
        PA["<b>Pipeline A</b><br/>obsidian-vault-digest<br/>消化 Inbox"]
        PC["<b>Pipeline C</b><br/>obsidian-vault-diagnose<br/>周度诊断 (只读)"]
        PD["<b>Pipeline D</b><br/>obsidian-skill-harvest<br/>技能收割 · Hermes①"]
    end

    %% ── AI 产出区 ──
    subgraph OUT["🔒 AI 产出区 · 可逆痕迹"]
        direction TB
        O1["03-Resources/_auto-digests/<br/>[agent]-*.md<br/>produced_by: agent"]
        O2["99-System/AI-Reports/<br/>周度报告"]
        O3["~/.claude/skills/<br/>用户批准的新 skill"]
    end

    %% ── 用户区 ──
    subgraph USR["👤 用户区 · AI 禁入"]
        direction TB
        U1["07-Knowledge/<br/>knowledge-card<br/>SECI: 内化"]
        U2["05-Externalization/<br/>cross-domain<br/>SECI: 外化"]
    end

    %% ── Memory ──
    MEM[("🧠 Memory 层 · Hermes 机制②<br/>~/.claude/.../memory/<br/>user · project · feedback · reference")]

    %% ── 连线 ──
    S1 --> I1
    S2 --> I2
    S3 --> I3
    S4 -.-> INB

    INB --> PA
    PA -->|"防套话阀门:<br/>≥1 真实 wikilink"| O1

    V[(整个 Vault<br/>只读扫描)] --> PC
    PC --> O2

    H[(对话历史<br/>jsonl)] --> PD
    PD -.->|"用户批准后"| O3

    O1 -.->|"👆 手动升级<br/>(硬约束)"| U1
    O2 -.->|"👆 手动触发"| U2

    MEM -.->|跨 session 加载| PA
    MEM -.->|跨 session 加载| PC
    MEM -.->|跨 session 加载| PD

    %% ── 样式 ──
    classDef aiBox fill:#e3f2fd,stroke:#1976d2,stroke-width:2px
    classDef userBox fill:#fff3e0,stroke:#f57c00,stroke-width:2px
    classDef memBox fill:#f3e5f5,stroke:#7b1fa2,stroke-width:2px
    classDef poolBox fill:#f5f5f5,stroke:#616161
    class OUT,AI aiBox
    class USR userBox
    class MEM memBox
    class INB,SRC poolBox
```

**SECI 分工**：

| SECI 阶段 | 谁做 | 产物 |
|---|---|---|
| 组合化（信息重组） | **AI** | `auto-digest` |
| 内化（用自己的话） | **你** | `knowledge-card` |
| 外化（跨域联想） | **你**（AI 只提示） | `cross-domain` |

## 文档索引

| 文档 | 你是谁 → 从这里开始 |
|---|---|
| [00 · 哲学与设计](docs/00-philosophy-and-design.md) | "我想先理解它为什么这么设计" |
| [01 · 环境准备](docs/01-environment-setup.md) | 小白第一步（装 Obsidian / Claude Code / 插件） |
| [02 · Vault 结构搭建](docs/02-vault-structure.md) | 从零建一个新 vault，或把旧 vault 改造成这套结构 |
| [03 · 模板系统](docs/03-templates.md) | 四类核心模板的 frontmatter 和用法 |
| [04 · 三条 Pipeline 部署](docs/04-pipelines.md) | 怎么装 + 调 + 验证三个 skill |
| [05 · Memory 长期记忆](docs/05-memory.md) | 让 AI 越来越懂你 |
| [06 · 多入口扩展](docs/06-multi-entry.md) | Telegram / X / RSS 接入 |
| [07 · 日常使用手册](docs/07-daily-usage.md) | 每天 / 每周 / 每月 你该怎么用 |
| [08 · 常见问题与排障](docs/08-troubleshooting.md) | 遇到坑怎么办 |

## 仓库结构

```
obsidianallmylife/
├── README.md                  # 双语着陆页（含 EN/中链接）
├── zh/                        # ← 你现在看的就是这里
│   ├── README.md              # 本文件
│   ├── MANUAL.md / .pdf / .docx
│   ├── docs/                  # 中文完整文档（9 篇）
│   ├── templates/             # 4 个 Obsidian 模板（Templater 格式）
│   └── memory-templates/      # 4 个 Claude Code 长期记忆模板
├── en/                        # 英文版（结构镜像 zh/）
├── skills/                    # 3 个 Claude Code skill（共享，prompt 用中文，Claude 双语都能跑）
│   ├── obsidian-vault-diagnose/   # Pipeline C 周度诊断
│   ├── obsidian-vault-digest/     # Pipeline A Inbox 消化
│   └── obsidian-skill-harvest/    # Pipeline D 技能收割
├── assets/                    # 共享图表
├── scripts/                   # PDF 构建脚本
└── LICENSE                    # MIT
```

## 两条核心硬约束

1. **可逆痕迹**：AI 产出的每个文件都有 `[agent]-` 前缀 + `produced_by: agent`，只能写进 `_auto-digests/` 和 `AI-Reports/` 两个隔离区。删掉这两个 folder，vault 毫发无损。
2. **防套话阀门**：任何 auto-digest 必须含 ≥1 条真实存在的 wikilink，找不到就不产出，杜绝 AI 伪洞见。

> 完整硬约束（4 条）及其设计哲学详见 [MANUAL.md 第 3.3 节](MANUAL.md#33-两条不可动摇的硬约束)。

## 许可

MIT。欢迎 fork、改造、分享你自己的变种。

## 致谢

- [NousResearch Hermes Agent](https://hermes-agent.nousresearch.com/) — 机制启发
- [Karpathy 关于用 LLM 构建个人知识库的分享](https://x.com/karpathy) — 工作流灵感
- Michael Polanyi《The Tacit Dimension》— SECI / 默会知识的理论基石
- Obsidian 官方 Web Clipper、Templater、Dataview 插件作者

---

*"Vault 不能替你思考，但它可以让你思考的路径变得清晰。"*
