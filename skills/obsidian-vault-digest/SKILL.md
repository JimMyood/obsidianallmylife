---
name: obsidian-vault-digest
description: Consumes raw clippings from Obsidian vault's inbox pools (Cubox, Clippings, Telegram) and produces structured auto-digest notes in 03-Resources/_auto-digests/. Every digest must contain ≥1 real wikilink to an existing vault note — otherwise the source is downgraded to pure collection. Trigger when user says "digest inbox", "消化一下 inbox", "digest N 条", or similar. Pipeline A of the obsidianallmylife auto-growth system.
---

# Obsidian Vault Digest (Pipeline A)

本 skill 消化 vault 原料池的新素材，产出符合 `tpl-auto-digest` 格式的笔记。

## Vault 路径

```
<VAULT_ROOT>
```

> **部署时替换**：把 `<VAULT_ROOT>` 替换成你 vault 的绝对路径。

## 原料池 & 处理策略

| 池 | 路径 | 处理后原文去向 |
|---|---|---|
| Cubox | `00-Inbox/Cubox/**/*.md` | frontmatter 加 `status: digested`，**移入** `00-Inbox/_processed/` |
| Clippings | `Clippings/**/*.md` | **保留原位**（尊重 Obsidian Web Clipper 自管目录），仅加 `status: digested` |
| Telegram | `00-Inbox/_from-telegram/**/*.md` | frontmatter 加 `status: digested`，**移入** `00-Inbox/_processed/` |

> 如你新增入口（RSS / Newsletter 等），在上表加一行并按 Cubox 策略处理。

## 执行流程

### Step 1 — 找出未处理原料

对各池扫描：frontmatter 中**不含** `status: digested` 的 .md 文件。用户可指定：
- "处理所有" → 全量
- "digest 3 条" → 限量
- "处理 Cubox" → 只扫一个池

**默认**：每次最多处理 10 条。

### Step 2 — 对每条素材分诊

读原文 + 原有 frontmatter。三档分诊：

| 档位 | 判断 | 动作 |
|---|---|---|
| 🌱 值得处理 | 内容有实质观点/数据/方法，且能关联到用户已有领域 | 生成 auto-digest（Step 3） |
| 📌 纯收藏 | 内容 OK 但关联度低，或用户领域外 | 只加 `status: digested`，不产出 digest |
| 🗑️ 噪音 | 营销稿 / 空洞观点 / 重复信息 | 加 `status: noise`，下次不再扫 |

### Step 3 — 生成 auto-digest（仅 🌱 档）

**严格按 `50-Templates/tpl-auto-digest.md` 格式**产出。

路径：`03-Resources/_auto-digests/YYYY-MM/[agent]-{slug}.md`
- `YYYY-MM` 按当前月份
- `{slug}` 从原文标题提取，限 30 字中文 / 50 字英文
- 若文件已存在，附加 `-2` / `-3`

Frontmatter 必填：
```yaml
type: auto-digest
date: YYYY-MM-DD
area: <从用户 area 清单中选一个>
source: <原素材 URL 或 vault 内路径>
source_type: tweet | article | podcast | paper | xhs-post | wechat-article
author: <原作者>
produced_by: agent
seci: 组合化
tags: [auto-digest, resource]
```

### Step 4 — **防套话阀门（关键）**

在 Step 3 写入之前，**必须** grep vault 找出至少 1 条相关的已有笔记路径：

```bash
# 用原文关键词搜 02-Areas / 07-Knowledge（不搜 03-Resources，防止 digest 自引）
rg -l "关键词1|关键词2" 02-Areas 07-Knowledge --type md
```

> ⚠️ **禁止搜 `03-Resources`**：digest 本身写入 `03-Resources/_auto-digests/`，若允许搜 03 会导致 AI 用已有 digest 关联新 digest，形成假相关。

- 找到 ≥1 条真实文件 → 在"可能的外化方向"字段写成真实 wikilink
- 找不到任何相关笔记 → **降级为📌纯收藏，不产出 digest**

**绝不允许凭空编造 wikilink**。

### Step 5 — 处理原素材

按上表差异化策略：
- Cubox / Telegram：append frontmatter 然后 `mv` 到 `00-Inbox/_processed/`
  - **移动前安全检查**：若 `00-Inbox/_processed/{文件名}` 已存在，附加 `-{YYYYMMDD-HHMMSS}` 时间戳后缀再移动，**绝不覆盖**
- Clippings：只 append frontmatter，不移动

### Step 6 — 终端报告

```
✅ 处理 N 条
  🌱 produced digests: X 条
  📌 pure collection: Y 条
  🗑️ noise: Z 条

digest 列表：
  - [[03-Resources/_auto-digests/YYYY-MM/[agent]-xxx]]
  - ...
```

## 硬约束

1. **可逆痕迹**：所有 digest 文件名含 `[agent]-` 前缀，frontmatter 含 `produced_by: agent`
2. **禁止跨区**：digest 只能写入 `03-Resources/_auto-digests/`。绝不允许写 `07-Knowledge` / `05-Externalization` / `02-Areas`
3. **禁止改用户笔记**：除原素材的 frontmatter `status` 字段外，不修改 vault 任何其他内容
4. **防套话阀门**：无真实 wikilink 就不产 digest
5. **iCloud 安全**：检测 `.icloud` 占位；遇同步冲突新建不覆盖
6. **范围限制**：不碰 `04-Archive/` 历史；不碰 `00-Inbox/` 根目录的手写笔记（文件名无 Cubox/Clipper 特征 → 视为人类未完成稿）

## 依赖

- `obsidian-cli` / `obsidian-markdown`（可选）
- `50-Templates/tpl-auto-digest.md`

## 验证（首次运行）

- 手动选 3 条素材，触发处理
- 每条 digest 用 Obsidian 图谱视图肉眼验证 wikilink 真实性
- frontmatter 字段完整符合 tpl schema
- 分诊结果是否和用户直觉一致
