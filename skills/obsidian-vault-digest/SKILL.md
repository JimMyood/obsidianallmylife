---
name: obsidian-vault-digest
description: Consumes raw clippings from the Obsidian vault's three inbox pools (Cubox, Clippings, Telegram) and produces structured auto-digest notes in 03-Resources/_auto-digests/. Every digest must contain ≥1 real wikilink to an existing vault note — otherwise the source is downgraded to pure collection. Trigger when user says "digest inbox", "消化一下 inbox", "处理 Cubox", "跑一次 digest", or similar. Pipeline A of the auto-growth system.
---

# Obsidian Vault Digest (Pipeline A)

本 skill 消化 vault 三个原料池的新素材，产出符合 `tpl-auto-digest` 格式的笔记。

## Vault 路径

```
<VAULT_ROOT>/
```

## 三个原料池 & 处理策略

| 池 | 路径 | 处理后原文去向 |
|---|---|---|
| Cubox | `00-Inbox/Cubox/**/*.md` | frontmatter 加 `status: digested`，**移入** `00-Inbox/_processed/` |
| Clippings | `Clippings/**/*.md` | **保留原位**（尊重 Obsidian Web Clipper 自管目录），仅加 `status: digested` |
| Telegram | `00-Inbox/_from-telegram/**/*.md` | frontmatter 加 `status: digested`，**移入** `00-Inbox/_processed/` |

## 执行流程

### Step 1 — 找出未处理原料

对三个池扫描：frontmatter 中**不含** `status: digested` 的 .md 文件。用户可指定：
- "处理所有" → 全量
- "处理 3 条" → 限量
- "处理 Cubox" → 只扫一个池

默认行为：每次最多**扫描** 10 条原料（避免单次消耗过大）。其中产出多少条 digest 取决于分诊结果——可能 10 条原料只出 3 条 digest + 5 条纯收藏 + 2 条噪音。

### Step 2 — 对每条素材分诊

读原文 + 原有 frontmatter（Cubox 含 `cubox_url`/`domain`/`tags`；Web Clipper 含 `source`/`author`/`published`）。

**三档分诊**：

| 档位 | 判断 | 动作 |
|---|---|---|
| 🌱 值得处理 | 内容有实质观点/数据/方法，且能关联到用户已有领域 | 生成 auto-digest（Step 3） |
| 📌 纯收藏 | 内容 OK 但关联度低，或用户领域外 | 只加 `status: digested`，不产出 digest |
| 🗑️ 噪音 | 营销稿 / 空洞观点 / 重复信息 | 加 `status: noise`，下次不再扫 |

### Step 3 — 生成 auto-digest（仅 🌱 档）

**严格按 `50-Templates/tpl-auto-digest.md` 格式**产出。

路径：`03-Resources/_auto-digests/YYYY-MM/[agent]-{slug}.md`
- `YYYY-MM` 按当前月份
- `{slug}` 从原文标题提取，**默认中文**（专有名词如 Claude / Obsidian / Karpathy 保留英文），限 30 字
- 如文件已存在，附加 `-2` / `-3`

Frontmatter 必填：
```yaml
type: auto-digest
date: YYYY-MM-DD
area: <从 tpl-auto-digest 的 area 清单里选一个>
source: <原素材的 url 或 vault 内路径>
source_type: tweet | article | podcast | paper | xhs-post | wechat-article
author: <原作者>
produced_by: agent
seci: 组合化
tags: [auto-digest, resource]
```

### Step 4 — **防套话阀门（关键）**

在 Step 3 写入之前，**必须** grep vault 找出至少 1 条相关的已有笔记路径：

```bash
# 示例：用原文的关键词搜 02-Areas / 07-Knowledge（不搜 03-Resources，防止 digest 自引）
rg -l "关键词1|关键词2" "02-Areas" "07-Knowledge" --type md
```

> ⚠️ **禁止搜 `03-Resources`**：digest 本身写入 `03-Resources/_auto-digests/`，若允许搜 03 会导致 AI 用已有 digest 关联新 digest，形成假相关。

- 找到 ≥1 条真实文件 → 在 "可能的外化方向" 字段写成真实 wikilink `[[02-Areas/xxx/某笔记]]`
- 找不到任何相关笔记 → **降级为 📌 纯收藏，不产出 digest**

绝不允许凭空编造 wikilink。写入后不做二次检查（浪费 token），但 prompt 阶段必须先有 grep 证据再下笔。

### Step 5 — 处理原素材

按上表策略：
- Cubox / Telegram：`obsidian-cli` append frontmatter 然后 `mv` 到 `00-Inbox/_processed/`
  - **移动前安全检查**：若 `00-Inbox/_processed/{文件名}` 已存在，附加 `-{YYYYMMDD-HHMMSS}` 时间戳后缀再移动，**绝不覆盖**
- Clippings：只 append frontmatter，不移动

### Step 6 — 终端报告

列出本次处理：
```
✅ 处理 N 条
  🌱 produced digests: X 条
  📌 pure collection: Y 条
  🗑️ noise: Z 条

digest 列表：
  - [[03-Resources/_auto-digests/2026-04/[agent]-xxx]]
  - ...
```

## 硬约束

1. **可逆痕迹**：所有 digest 文件名含 `[agent]-` 前缀，frontmatter 含 `produced_by: agent`。
2. **禁止跨区**：digest 只能写入 `03-Resources/_auto-digests/`。绝不允许写 `07-Knowledge` / `05-Externalization` / `02-Areas`。
3. **禁止改用户笔记**：除原素材的 frontmatter `status` 字段外，不修改 vault 任何其他内容。
4. **防套话阀门**：无真实 wikilink 就不产 digest。这是系统防止 AI 伪洞见的核心机制。
5. **iCloud 安全**：检测 `.icloud` 占位；如遇同步冲突新建不覆盖。
6. **范围**：不碰 `04-Archive/` 历史；不碰 `00-Inbox/` 根目录的手写笔记（无 Cubox/Clipper 特征视为人类未完成稿）。
7. **中文输出**：digest 内容全中文。

## 依赖

- `obsidian-cli` / `obsidian-markdown`
- `50-Templates/tpl-auto-digest.md`

## 验证（首次运行）

- 手动选 3 条 Cubox 素材，触发处理
- 每条 digest 用 Obsidian 图谱视图肉眼验证 wikilink 真实性
- frontmatter 字段完整符合 tpl schema
- 分诊结果是否和用户直觉一致
