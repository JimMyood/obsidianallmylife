---
name: obsidian-skill-harvest
description: Scans recent Claude Code conversation history to detect repeated instruction patterns that could be crystallized into reusable skills. Outputs a "skill candidates" section either embedded in the weekly AI report or as a standalone list. Never creates skills automatically — always proposes with evidence, user must explicitly approve. Trigger when user says "skill harvest", "找找能固化的技能", or when obsidian-vault-diagnose invokes it for chapter 6 of the weekly report. Pipeline D of the obsidianallmylife system.
---

# Obsidian Skill Harvest (Pipeline D)

扫描 Claude Code 最近的对话历史，找**反复出现的指令模式**，建议用户是否固化为新的 skill。

## 核心理念（借鉴 Hermes Agent）

Hermes agent 的学习机制之一是"从经验中生成 skill"。本 skill 复现这一机制，但**保守化**：
- AI 只**建议**，不自动生成 skill
- 所有建议必须有具体对话证据
- 用户明确点头后才由对话触发创建

## 对话历史位置

```
~/.claude/projects/<project-hash>/
```

实际路径以 `ls ~/.claude/projects/` 枚举为准。对话文件是 .jsonl 格式，每行一条消息。

## 执行流程

### Step 1 — 确定扫描窗口

- 默认：过去 7 天
- 可选：过去 14 / 30 天
- 用 `find ... -mtime -7` 筛

### Step 2 — 抽取"指令模式"

对每个 session 文件：
1. 找出所有 user 消息（`"type":"user"`）
2. 找重复出现的**动作意图**，特征词：
   - "把 X 转成 Y"、"帮我整理..."、"每次都..."、"再来一次"、"和上次一样"
   - 同一 pipeline 的重复触发（"跑一次 digest"出现 ≥3 次）
3. 粗略聚类（相同动词 + 相同对象 = 同类）

### Step 3 — 过滤

只保留满足以下**所有**条件的候选：
- 过去 7 天出现 ≥3 次
- 跨 ≥2 个 session（不是同一对话的连续催促）
- 有明确的输入 / 输出形状（能写成 prompt 的）
- 不是已存在的 skill 能覆盖的（先 `ls ~/.claude/skills/` 对比）

### Step 4 — 产出候选列表

对每条候选：

```markdown
### 候选 N：{简短名字，动宾结构}

**模式描述**：你最近反复让我做 {X 动作} 处理 {Y 对象}。

**证据（对话节选）**：
- session_id / 时间 1：「{用户原话节选}」
- session_id / 时间 2：「...」
- session_id / 时间 3：「...」

**若固化为 skill**：
- 调用方式：对话中说 `/{skill-name} {参数}` 或 "帮我 {X}"
- 预期输入：...
- 预期输出：...

**预估节省**：每次约 N 分钟 × 每周 M 次 ≈ NM 分钟/周

**是否批准？** [ ] 是，请代写 skill 骨架 / [ ] 否，这是偶然不值得固化
```

### Step 5 — 两种调用方式

**方式 A：独立调用** —— 用户说"skill harvest" → 输出候选列表给用户
**方式 B：作为 diagnose 的子任务** —— 结果嵌入周报第 6 章

### Step 6 — 用户批准后的创建流程

当用户说"批准候选 2，帮我建 skill"时：
1. 和用户敲定 skill 的 name / description / 流程步骤
2. 用 Write 创建 `~/.claude/skills/{skill-name}/SKILL.md`
3. 遵循已有 skill 格式（frontmatter `name` + `description` + markdown body）

## 硬约束

1. **禁止自动创建 skill**。必须用户明文批准。
2. **证据必须真实**。每条候选必引 ≥3 条对话原文节选。不能杜撰。
3. **避免噪音**：候选限 3 条以内。宁可少而准。
4. **隐私**：节选对话时不复制敏感内容（API keys / 私密地址等）。
5. **去重**：若功能已由现有 skill 覆盖，明说并跳过。

## 依赖

- Bash 读取 `~/.claude/projects/` 下 .jsonl
- 可选 `jq` 解析 JSONL

## 验证

- 首次运行后：用户挑 1 条候选批准，确认生成的 skill 确实能用 `/{name}` 触发
- 若 2 次运行都给 0 候选：说明窗口不够长或 AI 没抓到模式，调整过滤阈值
