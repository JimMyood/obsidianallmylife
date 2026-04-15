# 00 · 哲学与设计

> 在动手之前，花 10 分钟理解这套系统"为什么长这样"。理解了设计，你在遇到意外情况时才能自己判断，而不是被文档锁死。

---

## 1. 起点：第二大脑为什么会死

几乎所有人搭 Obsidian / Notion / Logseq，都会在三个月内遇到同一个困境：

- **Inbox 越积越多**，消化不过来
- **笔记之间没连接**，vault 是堆，不是图
- **尝试上 AI**，AI 要么不懂你的结构，要么瞎写污染 vault

这不是工具不行，是**没有一套让 vault 自己长大的机制**。信息进来→没人整理→越来越乱→你放弃。

这套系统要解决的就是这个循环。

---

## 2. 哲学：SECI 知识转化模型

[野中郁次郎](https://en.wikipedia.org/wiki/Ikujiro_Nonaka) 提出知识在组织里转化的四个阶段：

| 阶段 | 英文 | 方向 | 举例 |
|---|---|---|---|
| **共同化** | Socialization | 默会 → 默会 | 师傅带徒弟、观察他人操作 |
| **外化** | Externalization | 默会 → 显性 | 把你的直觉写下来 |
| **组合化** | Combination | 显性 → 显性 | 整理已有资料、摘要、分类 |
| **内化** | Internalization | 显性 → 默会 | 读完规则并反复用到实践中 |

为什么对 AI 很重要？

> **AI 擅长"组合化"，不擅长"外化"和"内化"。**

AI 可以把一堆资料总结成结构化摘要（组合化），但它不能替你把直觉外化成语言，也不能替你把规则内化成身体记忆。那是你自己的事。

**这条分界线就是整个系统的根基：**

```mermaid
flowchart TB
    subgraph AI_ZONE["🤖 AI 的职责范围"]
        C["<b>组合化</b><br/>显性 → 显性<br/>把别人的资料整理成你能用的摘要"]
    end

    subgraph USER_ZONE["👤 你的职责范围 (AI 不可越界)"]
        S["<b>共同化</b><br/>默会 → 默会<br/>和他人交流、观察"]
        E["<b>外化</b><br/>默会 → 显性<br/>把直觉写成语言"]
        I["<b>内化</b><br/>显性 → 默会<br/>把规则用进实践"]
    end

    S -->|经验积累| E
    E -->|产生资料| C
    C -->|给你材料| I
    I -->|新的身体记忆| S

    classDef aiStyle fill:#e3f2fd,stroke:#1976d2,stroke-width:2px
    classDef userStyle fill:#fff3e0,stroke:#f57c00,stroke-width:2px
    class AI_ZONE,C aiStyle
    class USER_ZONE,S,E,I userStyle
```

| SECI 阶段 | 承担方 | AI 权限 |
|---|---|---|
| 共同化 | 你（和他人交流） | 无关 |
| 组合化 | **AI** | 可以写入隔离区 |
| 内化（写 knowledge-card） | **你** | 只能建议升级候选，不代写 |
| 外化（跨域联想） | **你** | 只能提示机会，不代写 |

---

## 3. Hermes 启发的四个机制

[NousResearch 的 Hermes Agent](https://hermes-agent.nousresearch.com/) 是一个"会自己生长的 AI agent"。它的四大机制很值得借鉴，但本系统**不部署 Hermes 本体**——而是把它的机制移植到 Obsidian + Claude Code 原生能力里。

### 机制 ①：Skill 从经验自动生成

**Hermes 做法**：agent 用多了，会把重复动作固化成 skill。
**本系统做法**：Pipeline D（skill-harvest）每周扫你和 AI 的对话历史，发现"你又让我做 X 了"，建议把 X 固化成 Claude Code skill。**永远建议，从不自动创建**。

### 机制 ②：跨 session 长期记忆 + 用户建模

**Hermes 做法**：agent 记住"你是谁、在干什么、习惯是什么"。
**本系统做法**：扩展 Claude Code 自带的 `MEMORY.md` 索引系统到 4 种类型（user / feedback / project / reference）+ 每月用 `consolidate-memory` skill 整理。

### 机制 ③：多入口（Telegram / 邮件 / 对话）

**Hermes 做法**：你在哪都能喂它素材。
**本系统做法**：Obsidian 官方 Web Clipper、Cubox、Telegram MCP、直接对话，四条入口都落到 `00-Inbox/` 或 `Clippings/`，然后被 Pipeline A 统一消化。

### 机制 ④：自托管 + 数据主权

**Hermes 做法**：你自己部署，数据不外流。
**本系统做法**：Obsidian vault 在你本地（或 iCloud/Dropbox），Claude Code CLI 也本地跑，Memory 也在本地。唯一外部依赖就是 Anthropic API（和 Hermes 用任何 LLM API 一样）。无新增 SaaS。

---

## 4. 两条不可动摇的硬约束

这两条是 AI 和 vault 之间的**契约**。违反了，系统会崩。

### 硬约束 A：可逆痕迹

> **AI 写的东西必须一眼能识别、一键能删掉。**

具体实现：

- AI 产出文件名必须带 `[agent]-` 前缀
- frontmatter 必须含 `produced_by: agent`
- AI 只能写进 `_auto-digests/` 和 `AI-Reports/` 两个隔离区，**不得**写进用户的 Areas / Knowledge / Externalization
- 升级（从 digest 变成 knowledge-card）**只能由你手动做**

**为什么**：如果 AI 可以随便往哪儿写，两周后你打开 vault 会看到一堆自己不认识的笔记，不知道哪些是自己想法、哪些是 AI 脑补。那一刻系统就死了——因为你不敢再信它。

### 硬约束 B：防套话阀门

> **AI 写 auto-digest 前必须先 grep vault 找到 ≥1 条真实存在的已有笔记，作为 wikilink 写入。找不到相关笔记 → 降级为纯收藏，不产出 digest。**

**为什么**：AI 很容易写出"看似有洞见实则套话"的笔记。防止这件事唯一可靠的办法是**强迫它把新信息接入你已有的知识网络**。如果接不上，说明这条信息对你还不是"有相关性的知识"，只是"收藏"——不值得 digest。

这条约束还有一个副作用：**随着你 vault 变大，digest 质量会自然提升**。因为可以找到的关联越多，AI 的"发芽"越有根。

---

## 5. 三层结构：原料 / 产出 / 审阅

整套系统其实就是一条管道：

```
原料池                AI 加工                 你的审阅
─────────           ─────────              ─────────
Cubox                Pipeline A             周度报告
Clippings     ──►    (digest)         ──►  (diagnose)
Telegram                                    ↓
手写                                         你决定：
                                            升级 / 删 / 留
```

**原料池**：`00-Inbox/` + `Clippings/`，由插件和 MCP 自动填充
**AI 加工**：Pipeline A（每日 digest）+ Pipeline C（每周 diagnose）+ Pipeline D（每周 skill harvest）
**你的审阅**：每周花 30 分钟读周报 → 批准升级候选 → 批量清理无价值 digest

---

## 6. 为什么这样设计可以复用

这套系统没有任何"特定领域"的假设。它只要求：

1. 你用 Obsidian（或任何基于文件的笔记系统）
2. 你用 Claude Code（或任何能运行 skill 的 AI CLI）
3. 你愿意接受 SECI 的分工哲学（AI 不代你思考）

分区名（如 `02-Areas`）、模板名（如 `tpl-auto-digest`）、area 清单（摄影 / 视频 / ...）——这些你都可以按自己的习惯改。但**三条 Pipeline、四种 Memory、两条硬约束**是系统的骨架，改了就不是这套系统了。

---

## 7. 什么人不适合这套系统

诚实说，这系统不适合：

- **只想要"更快的搜索"的人**：用 Notion AI 或 Obsidian 自带的 Smart Connections 更划算
- **不愿意读周报的人**：没有审阅闭环，系统 2 周后就死
- **希望 AI 代写洞察的人**：系统被设计成不这样做
- **vault 里有 10,000+ 历史笔记的人**：Pipeline 在这么大的池子里运行开销很大，需要调参（见 [08 常见问题](08-troubleshooting.md)）

适合你的信号：

- 你剪藏很多，消化不过来
- 你想让 Obsidian 真的"长大"，不只是仓库
- 你愿意每周 30 分钟审阅，换一个能自己运转的系统
- 你对 AI 既有期待也有警惕（这很好，系统就是为这种人设计的）

---

**下一步** → [01 · 环境准备](01-environment-setup.md)
