# 03 · 模板系统

> 四个核心模板，对应 SECI 四类产物。把它们拷进你的 `50-Templates/`，然后配 Templater 就能用。

---

## 1. 四个模板的角色

| 模板 | 作用 | 谁在用 |
|---|---|---|
| `tpl-auto-digest.md` | AI 消化 Inbox 产出的格式 | **AI**（Pipeline A） |
| `tpl-knowledge-card.md` | 你内化后写的知识卡片 | **你**（手动） |
| `tpl-cross-domain.md` | 跨域联想（两个以上领域碰撞） | **你**（手动，AI 只建议） |
| `tpl-ai-weekly-report.md` | 周度诊断报告格式 | **AI**（Pipeline C） |

**权限边界（极重要）**：

- AI **只能写**用 `tpl-auto-digest.md` 和 `tpl-ai-weekly-report.md` 产出的文件
- 其他两个（`tpl-knowledge-card.md`、`tpl-cross-domain.md`）**只能由你手动新建**——AI 可以"建议你用它写一篇"，但不代写

---

## 2. 四个模板全文

直接去本仓库的 [`templates/`](../templates/) 目录拷贝。以下是每个模板的讲解。

### 2.1 tpl-auto-digest.md

**对应 SECI 阶段**：组合化（已有信息重组）

```yaml
---
type: auto-digest
date: <% tp.date.now("YYYY-MM-DD") %>
area: <!-- 必填：从你的 Area 清单里选一个 -->
source: <!-- 必填：原文 URL -->
source_type: <!-- tweet / article / podcast / paper / xhs-post / wechat-article -->
author: <!-- 原作者 handle 或名称 -->
produced_by: agent          # ← 关键字段：标记 AI 产出
seci: 组合化
tags:
  - auto-digest
  - resource
---

# <!-- 标题，由代理从原文提炼 -->

## 原文链接

## 为什么值得看（1-2 句）
<!-- 代理判断：这条信息为什么对你的 Area 有价值？-->

## 精华摘要（3-5 bullet）
- 
- 

## 和我有关的问题
<!-- 代理提示：这条信息触发了什么你可以在 05-Externalization 思考的问题？-->

## 可能的外化方向
<!-- 代理会在此写具体的 wikilink 建议。
     这是"防套话阀门"的落地——必须是真实存在的笔记 -->

---
<!-- 代理处理日志 -->
<!-- 抓取时间 / 分类依据 / 相关性评分 -->
```

**frontmatter 字段解读**：

- `produced_by: agent` —— 让 Dataview 能过滤出 AI 产出（可逆痕迹）
- `seci: 组合化` —— 明确标记这是组合化产物，不是外化/内化
- `area` —— 让 Dataview 能按领域统计
- `source_type` —— 让你能按来源看（哪些来源价值高）

### 2.2 tpl-knowledge-card.md

**对应 SECI 阶段**：内化（把显性知识用自己的话重写）

```yaml
---
type: wiki
date: <% tp.date.now("YYYY-MM-DD") %>
area: "[[相关领域]]"
tags: []
---

# <% tp.file.cursor(1) %>

## 定义
<!-- 一句话定义，要能独立看懂 -->

## 要点
- 
- 

## 示例
<!-- 具体、鲜活、可想象 -->

## 相关概念
- [[]]

## 参考
<!-- 来源：书 / 课程 / 对话 / 实践 -->
```

**核心约束（你给自己立的）**：

- 每条 knowledge-card 必须**用你自己的话**写
- 不允许复制粘贴原文超过 15 字
- "相关概念"至少 1 个 wikilink
- 如果写不出自己的话 → 说明还没内化，放弃这张卡，回去再读几遍

### 2.3 tpl-cross-domain.md

**对应 SECI 阶段**：外化（把默会的联想写成显性）

```yaml
---
type: cross-domain
date: <% tp.date.now("YYYY-MM-DD") %>
domains: []
tags:
  - externalization
  - insight
seci: 外化
---

# 联想：<% tp.file.cursor(1) %>

## 触发场景
<!-- 我在做什么的时候想到了这个 -->

## 联想内容
<!-- 写下来，不管多粗糙 -->

## 涉及的领域连接
- **领域 A**：
- **领域 B**：
- **连接点**：

## 这个想法能往哪走？
<!-- 能写论文？能做内容？能改善工作流？还是纯粹有趣？ -->
```

**为什么 AI 不代写这个**：跨域联想本质上是**直觉的外显化**。AI 可以看出"A 和 B 的确有共同点"，但**你为什么此刻想到它们**是你的私有经验。AI 代写等于伪造思考。

### 2.4 tpl-ai-weekly-report.md

AI 产出的周度报告模板。细节见 [04 · 三条 Pipeline 部署](04-pipelines.md) 和 [`templates/`](../templates/) 目录。

---

## 3. 把模板装进 Templater

1. 把 [`templates/`](../templates/) 里四个 .md 文件拷到你 vault 的 `50-Templates/` 目录
2. Obsidian → Settings → Templater
3. **Template folder location** 填 `50-Templates`
4. 勾选 **Trigger Templater on new file creation**
5. （进阶）在 **Folder Templates** 里可以为不同目录设置默认模板：
   - `05-Externalization/跨域联想/` → `tpl-cross-domain`
   - `07-Knowledge/` → `tpl-knowledge-card`
   - `99-System/AI-Reports/` → `tpl-ai-weekly-report`（这样 AI 新建周报时能继承格式）

---

## 4. 按你的领域修改 area 清单

打开 `tpl-auto-digest.md`，frontmatter 里的 `area` 字段注释写着"从你的 Area 清单里选一个"。改成你自己的领域，比如：

```yaml
area: <!-- 必填：编程 / 摄影 / 写作 / 健身 / 投资 / ... -->
```

同样改 `source_type`：

```yaml
source_type: <!-- tweet / article / podcast / paper / book / newsletter -->
```

这些清单会被 Pipeline A 参考做分诊。

---

## 5. 不要自己瞎加字段

模板 frontmatter 是和 Pipeline / Dataview 的**契约**。以下字段**不要改名**：

- `type`（所有模板通用的类型标识）
- `produced_by`（区分 AI 和你）
- `date`
- `tags`

你可以**加字段**（比如 `difficulty`、`project`），但不要**删或改名**上面那些。

---

**下一步** → [04 · 三条 Pipeline 部署](04-pipelines.md)
