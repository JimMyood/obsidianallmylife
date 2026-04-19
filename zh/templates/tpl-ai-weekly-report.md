---
type: ai-weekly-report
week: <% tp.date.now("YYYY-[W]ww") %>
date: <% tp.date.now("YYYY-MM-DD") %>
area: system-diagnosis
produced_by: agent
tags:
  - ai-report
  - weekly
  - review
---

# AI 周度诊断 · <% tp.date.now("YYYY-[W]ww") %>

> 本报告由 `obsidian-vault-diagnose` skill 自动生成。仅读取 vault，不修改任何已有笔记。
> 所有建议需你手动执行才会生效。

---

## 1. 本周 Inbox 分布

| area / 主题 | Cubox | Clippings | 手写 / Daily | Telegram | 合计 |
|---|---|---|---|---|---|
|  |  |  |  |  |  |

**观察**：<!-- 代理一句话：本周哪个领域吃得最多？与你声明的 focus 是否一致？ -->

---

## 2. 孤岛笔记清单（0 入链 + 0 出链）

<!-- 代理扫 02-Areas / 03-Resources / 07-Knowledge 下的孤岛笔记。
     每条附：文件路径 + 一句话内容摘要 + 建议（归档 / 补链 / 扩写）。限 10 条。-->

- 

---

## 3. 反复出现的主题

<!-- 代理对本周新笔记做关键词聚类，找出出现 ≥3 次的主题。
     提示：这可能是你正在孕育的一个问题意识。-->

- 

---

## 4. 建议双链（未建立的链接机会）

<!-- 格式：
  - [[笔记A]] ↔ [[笔记B]]
    - 证据（A 中的片段）：
    - 证据（B 中的片段）：
    - 关联理由：
-->

- 

---

## 5. 升级候选（Pipeline B）

### 5.1 建议升级为 knowledge-card 的 digest
<!-- 同一 area 被反复引用的 digest，值得你用自己的话内化 -->

- 

### 5.2 建议写 tpl-cross-domain 的主题
<!-- 跨 ≥2 个 area 共引的主题，值得你停下来写一篇外化 -->

- 

---

## 6. 本周技能候选（Pipeline D · skill-harvest）

<!-- 代理扫对话历史，发现反复出现的指令模式。每条附：
  - 模式描述（你重复让我做的那件事）
  - 证据（对话中的 N 条示例）
  - 若固化后的调用方式（/skill-name + 参数）
  - 预估节省：每次 X 分钟 × 每周 Y 次
-->

- 

---

## 本周数据看板

```dataview
TABLE area AS "领域", source_type AS "来源", date AS "日期"
FROM "03-Resources/_auto-digests"
WHERE date >= date(today) - dur(7 days)
SORT date DESC
```

```dataview
TABLE WITHOUT ID
  length(rows) AS "本周 digest 总数",
  length(filter(rows, (r) => length(r.file.inlinks) > 0)) AS "已被引用",
  length(filter(rows, (r) => length(r.file.outlinks) >= 1)) AS "含真实双链"
FROM "03-Resources/_auto-digests"
WHERE date >= date(today) - dur(7 days)
GROUP BY true
```

---

## 你的下一步

- [ ] 批量清理本周无价值 digest（在 `03-Resources/_auto-digests/` 搜 `produced_by: agent` + 本周日期）
- [ ] 升级 1 条 digest 为 knowledge-card
- [ ] 写 1 条 tpl-cross-domain
- [ ] 批准 / 忽略本周技能候选
