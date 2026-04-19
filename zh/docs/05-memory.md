# 05 · Memory 长期记忆

> 让 AI 跨 session 记住你是谁、在做什么、喜欢怎么被帮——对应 Hermes 机制 ②。

---

## 1. Claude Code 的 Memory 机制

Claude Code 有一个简单但强大的长期记忆系统：

- 每个项目目录对应一个 memory 文件夹：`~/.claude/projects/<project-hash>/memory/`
- 该目录下有一个索引文件 `MEMORY.md`
- **每次新对话启动时**，`MEMORY.md` 自动加载进 AI 的 context
- `MEMORY.md` 里引用的其他 .md 文件按需加载

所以你要做两件事：① 把"该记住的东西"写成单独的 .md 文件；② 在 `MEMORY.md` 里挂一个链接。

## 2. 四种 Memory 类型

| 类型 | 存什么 | 什么时候写 | 什么时候读 |
|---|---|---|---|
| **user** | 你是谁、你的偏好、你的背景 | 对话中学到用户新信息时 | 回答需要 tailor 到用户时 |
| **feedback** | 用户纠正过的行为 | 用户说"别这样"/"就这样" 时 | 做类似动作时回忆 |
| **project** | 当前项目的目标、约束、进度 | 项目节点变化时 | 任何涉及此项目的任务 |
| **reference** | 外部资源的位置、结构 | 发现新资源时 | 需要查外部资源时 |

这个分类直接借鉴自 Claude Code 官方 memory 最佳实践。

## 3. 本系统用的四个核心 Memory 文件

全部模板在 [`memory-templates/`](../memory-templates/) 目录，拷贝到你自己的 memory 目录：

```bash
# 找到你的 memory 目录（Claude Code 按"项目目录"hash 命名）
ls ~/.claude/projects/
# 假设结果有一个叫 -Users-you-Documents-Work 的
export MEM=~/.claude/projects/-Users-you-Documents-Work/memory

# 拷贝模板（在仓库根目录运行）
cp zh/memory-templates/*.md "$MEM/"

# 打开 MEMORY.md 按你的情况改
open "$MEM/MEMORY.md"  # macOS
```

### 3.1 project_vault_structure.md

**作用**：告诉 AI 你 vault 的分区、SECI 分工、AI 允许写入的目录。这是防止 AI 越界写入的护栏。

核心内容模板：

```markdown
**Vault 路径**：<你的 vault 绝对路径>

**目录语义**：（粘贴 02-vault-structure.md 里的那张表）

**AI 写入权限**：
- ✅ 允许写：`03-Resources/_auto-digests/` / `99-System/AI-Reports/`
- ✅ 允许修改 frontmatter `status`：Inbox 原料池
- 🚫 禁止写入：`02-Areas/` / `05-Externalization/` / `07-Knowledge/`
- 🚫 禁止修改：任何用户已存在笔记的正文
- 🚫 禁止扫描：`04-Archive/` （只允许必要时 grep）

**可逆痕迹约定**：文件名 `[agent]-` 前缀 + frontmatter `produced_by: agent`
**防套话阀门**：auto-digest 必须含 ≥1 真实 wikilink
```

### 3.2 project_active_focus.md

**作用**：告诉 AI 你这个月在忙什么、学什么。每月更新一次。

核心内容模板：

```markdown
**更新周期**：每月第一个周一。

**2026-04 当前**：
- 主业领域：<列出 2-3 个>
- 正在深化的技能：<列出 2-3 个>
- 正在进行的项目：
  - 项目 A（截止日期）
  - 项目 B
- 本月关注信号：<最近在读/想什么>
```

### 3.3 user_seci_style.md

**作用**：告诉 AI 你的思考风格和对 AI 的期待。一次写好，长期生效。

核心内容模板：

```markdown
**我的 SECI 风格**：
- 重视外化（从直觉到语言）
- 知识卡片要用自己的话，反对复制粘贴
- 偏爱跨域联想
- 不希望 AI 代写外化和内化

**对 AI 的期待**：
- 像"勤快的实习生 + 有品味的观察者"
- 过滤噪音、呈现相关性、留"想"给我
- 不要套话、不要伪洞见

**沟通偏好**：<中文 / 英文、简洁 / 详细、直球 / 苏格拉底式>
```

### 3.4 reference_obsidian_paths.md

**作用**：告诉 AI 所有关键路径——vault / skills / memory / 对话历史——免得每次对话都要重新问。

核心内容模板：

```markdown
**Obsidian vault**：<绝对路径>
- Dashboard：<path>/Knowledge Dashboard.md
- 模板库：<path>/50-Templates/
- AI 产出区：<path>/03-Resources/_auto-digests/, <path>/99-System/AI-Reports/
- 原料池：<path>/00-Inbox/Cubox/, <path>/Clippings/, <path>/00-Inbox/_from-telegram/

**Claude Code**：
- skill 目录：~/.claude/skills/
- 本项目 memory：~/.claude/projects/<hash>/memory/
- 对话历史（Pipeline D 扫描目标）：~/.claude/projects/<hash>/*.jsonl

**Dataview 查询约定**：
- AI 产出：`WHERE produced_by = "agent"`
- 孤岛：`WHERE length(file.outlinks) = 0 AND length(file.inlinks) = 0`

**触发入口**：
- 周报：「跑一次 diagnose」
- Inbox 消化：「digest N 条」
- 技能收割：「skill harvest」
```

## 4. MEMORY.md 索引

`MEMORY.md` 是总目录，每条记忆一行：

```markdown
# Memory Index

- [用户的语言与反馈风格偏好](user_language_and_style.md) — 中文 / 苏格拉底式
- [用户的 SECI 思考节奏与产出风格](user_seci_style.md) — 信外化、要内化自写
- [Vault 结构与 AI 边界](project_vault_structure.md) — 分区、SECI 分工、AI 权限（核心）
- [当前月度关注领域](project_active_focus.md) — 本月在忙什么
- [Obsidian 相关路径](reference_obsidian_paths.md) — 路径速查
```

**规则**：
- 每条链接后一句话 hook（帮 AI 快速判断相关性）
- 总长度 < 200 行（Claude Code 超过 200 行会截断）
- 按类型聚类（user 放一起、project 放一起）

## 5. Memory 的更新时机

### 实时更新（对话中触发）

- 用户说"记住这个..." → 立即判断属于哪类（user/feedback/project/reference），找对应文件写入
- 用户纠正 AI 行为 → 更新 `feedback_*.md`
- 项目节点变化（启动 / 结束 / 里程碑）→ 更新 `project_active_focus.md`

### 定期更新（自动或手动触发）

- **每月第一个周一**：跑 `anthropic-skills:consolidate-memory`（如果你装了 Anthropic 官方 skill 包），自动整理冗余、合并相似条目
- **每周一读周报时顺便**：检查 `project_active_focus.md` 是否还对

## 6. Memory 不是什么

**不要**往 Memory 里写：

- 代码规范、项目结构（这些在 vault 或代码里可读出）
- 对话里的一次性细节（除非是确立长期偏好）
- 任何可以用 `git log` / `grep` 找到的事实

**要**往 Memory 里写：

- 你是谁、做什么（持续有效）
- 你纠正过的行为（避免重复犯错）
- 项目的"why"（代码只说 what）
- 外部资源的位置（下次省得再问）

## 7. Memory 健康度自检

每月一次打开 `MEMORY.md`，问自己：

- 有没有重复的条目？
- 有没有过期的"当前状态"（比如描述了一个已结束的项目）？
- AI 最近有没有在同一个话题上反复问"你是谁 / 在做什么"？如果有，说明相关 memory 可能缺失

---

**下一步** → [06 · 多入口扩展](06-multi-entry.md)
