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

## 五分钟快速开始

1. 装 [Obsidian](https://obsidian.md) 和 [Claude Code](https://claude.com/claude-code)
2. Clone 本仓库
3. 按 [docs/02-vault-structure.md](docs/02-vault-structure.md) 建好 vault 目录
4. 把 [templates/](templates/) 里的模板拷进你 vault 的 `50-Templates/`
5. 把 [skills/](skills/) 三个 skill 拷进 `~/.claude/skills/`
6. 在 Claude Code 对话里说："跑一次 diagnose"

10 秒验证：`~/.claude/skills/obsidian-vault-diagnose/SKILL.md` 存在 → skill 就位。

## 完整架构

```
┌──────────── 入口层 ──────────────────────────────┐
│  Cubox                →  00-Inbox/Cubox/           │
│  Obsidian Web Clipper →  Clippings/                │
│  Telegram             →  00-Inbox/_from-telegram/  │
│  手写 / 对话          →  00-Inbox/  (根目录)        │
└────────────────────────┬───────────────────────────┘
                         ▼
                三个原料池 (Pipeline A 扫描目标)
                         │
         ┌───────────────┼───────────────┐
         ▼               ▼               ▼
    Pipeline A      Pipeline C      Pipeline D
    Inbox 分诊      周度诊断        Skill-Harvest
    + auto-digest   + 升级建议      (对话→可复用技能)
         │               │               │
         ▼               ▼               ▼
    03-Resources/   99-System/      ~/.claude/skills/
    _auto-digests/  AI-Reports/     (新自动化)
                         ▼
                Memory 长期记忆（用户建模）
                         ▼
                ~/.claude/.../memory/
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
├── README.md                  # 本文件
├── docs/                      # 中文完整文档（9 篇）
├── skills/                    # 3 个 Claude Code skill
│   ├── obsidian-vault-diagnose/   # Pipeline C 周度诊断
│   ├── obsidian-vault-digest/     # Pipeline A Inbox 消化
│   └── obsidian-skill-harvest/    # Pipeline D 技能收割
├── templates/                 # 4 个 Obsidian 模板（Templater 格式）
├── memory-templates/          # 4 个 Claude Code 长期记忆模板
└── LICENSE                    # MIT
```

## 硬约束（系统的信任基础，不可越界）

1. **可逆痕迹**：AI 产出独立 folder + 文件名 `[agent]-` 前缀 + frontmatter `produced_by: agent`
2. **禁止跨区升级**：AI 只能写进自己的 folder；升级到用户区必须手动
3. **防套话阀门**：任何 auto-digest 必须含 ≥1 条真实存在的 wikilink，找不到就不产出
4. **AI 不代人思考**：AI 可以建议你写什么，不代你写"内化"和"外化"

## 许可

MIT。欢迎 fork、改造、分享你自己的变种。

## 致谢

- [NousResearch Hermes Agent](https://hermes-agent.nousresearch.com/) — 机制启发
- [Karpathy 关于用 LLM 构建个人知识库的分享](https://x.com/karpathy) — 工作流灵感
- Michael Polanyi《The Tacit Dimension》— SECI / 默会知识的理论基石
- Obsidian 官方 Web Clipper、Templater、Dataview 插件作者

---

*"Vault 不能替你思考，但它可以让你思考的路径变得清晰。"*
