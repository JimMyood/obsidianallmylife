# 04 · 三条 Pipeline 部署

> 装三个 Claude Code skill，配置 vault 路径，跑起来。

---

## 1. 三条 Pipeline 速查

| Pipeline | Skill 名 | 输入 | 输出 | 触发 |
|---|---|---|---|---|
| **A · 消化 Inbox** | `obsidian-vault-digest` | `00-Inbox/Cubox/` + `Clippings/` + `00-Inbox/_from-telegram/` | `03-Resources/_auto-digests/YYYY-MM/[agent]-*.md` | 对话说 "digest" |
| **C · 周度诊断** | `obsidian-vault-diagnose` | 整个 vault（只读） | `99-System/AI-Reports/YYYY-[W]WW.md` | 对话说 "diagnose" |
| **D · 技能收割** | `obsidian-skill-harvest` | `~/.claude/projects/.../` 对话历史 | 候选列表（不落盘，显示或嵌入周报） | 对话说 "skill harvest" 或自动嵌入 Pipeline C |

Pipeline B（升级建议）不是独立 skill——它是 Pipeline C 周报里的第 5 章内容。

---

## 2. 装 skill

### 2.1 拷贝

```bash
# 在本仓库根目录
cp -R skills/obsidian-vault-diagnose ~/.claude/skills/
cp -R skills/obsidian-vault-digest ~/.claude/skills/
cp -R skills/obsidian-skill-harvest ~/.claude/skills/

# 验证
ls ~/.claude/skills/ | grep obsidian
```

应该看到至少：
```
obsidian-skill-harvest
obsidian-vault-diagnose
obsidian-vault-digest
```

### 2.2 配置 vault 路径

三个 skill 的 SKILL.md 里都有一个占位符 `<VAULT_ROOT>`。替换成你的真实路径：

```bash
# macOS + iCloud 示例
export VAULT="/Users/$(whoami)/Library/Mobile Documents/iCloud~md~obsidian/Documents/MyVault"

# Linux 本地 vault 示例
# export VAULT="$HOME/Obsidian/MyVault"

# 一次性替换三个 SKILL.md 里的占位符
for s in obsidian-vault-diagnose obsidian-vault-digest obsidian-skill-harvest; do
  sed -i.bak "s|<VAULT_ROOT>|$VAULT|g" ~/.claude/skills/$s/SKILL.md
  rm ~/.claude/skills/$s/SKILL.md.bak
done

# 验证替换
grep -l "<VAULT_ROOT>" ~/.claude/skills/obsidian-*/SKILL.md || echo "All placeholders replaced"
```

### 2.3 重启 Claude Code 让它扫到新 skill

关闭所有 Claude Code session，重新启动。然后在对话里输入：

```
跑一次 diagnose
```

如果看到 "Launching skill: obsidian-vault-diagnose"，就成功了。

---

## 3. Pipeline C（周度诊断）首次跑通

对话里说："跑一次 diagnose"

AI 会：

1. 读取 vault 过去 7 天的 Inbox、Daily、Areas、Resources、Knowledge、Externalization
2. 找孤岛、反复主题、建议双链、升级候选
3. 在 `99-System/AI-Reports/YYYY-[W]WW.md` 落盘
4. 在对话里给你 top 3 最值得看的发现

**首次跑验证清单**：

- [ ] 报告文件是否生成？
- [ ] 孤岛清单是否准确（用 Dataview `WHERE length(file.outlinks) = 0` 交叉验证）
- [ ] 建议双链抽 3 条，打开目标文件看是否真的相关
- [ ] 报告的"本周 Inbox 分布"数字对不对

如果全部通过，你已经验收了 Pipeline C。**不要立刻上 Pipeline A**，先让 Pipeline C 跑 1-2 周，建立对 AI 分析质量的信任。

---

## 4. Pipeline A（消化 Inbox）首次跑通

**等 Pipeline C 跑稳定再开这个**。

对话里说："digest 3 条 Cubox"（只处理 3 条，先小试）

AI 会：

1. 扫 `00-Inbox/Cubox/` 里 frontmatter 中**没有** `status: digested` 的文件
2. 对每条分诊：🌱值得处理 / 📌纯收藏 / 🗑️噪音
3. 对🌱档，grep vault 找 ≥1 个相关已有笔记，按 `tpl-auto-digest` 产出 digest
4. 原文件加 `status: digested`，移进 `00-Inbox/_processed/`
5. 在对话里列出本次产出

**首次跑验证**：

- [ ] 打开生成的 digest 文件，"可能的外化方向"字段里的 wikilink 是否真实存在？
- [ ] 用 Obsidian 图谱视图看看新 digest 是否已被连接进图
- [ ] 分诊结果和你直觉一致吗？如果 AI 把噪音标成🌱，说明 prompt 要调
- [ ] 原文件是否正确加了 `status: digested`？

---

## 5. Pipeline D（技能收割）首次跑通

**至少用系统 2-3 周再开这个**。太早跑没足够的对话历史。

对话里说："skill harvest"

AI 会扫 `~/.claude/projects/.../` 下的 `.jsonl` 对话文件，找反复出现的指令模式，输出候选列表。

候选长这样：

```
### 候选 1：批量整理社交平台对标账号

**模式**：你过去 14 天里 5 次让我"帮我整理这个账号的风格 / 内容矩阵 / 选题"

**证据**：
- 2026-04-03：「这个账号 @xxx 的选题主要是什么？」
- 2026-04-08：「帮我分析 @yyy 的内容矩阵」
- ...

**若固化为 skill**：`/analyze-account <url>`
**预估节省**：每次 10 分钟 × 每周 3 次
**是否批准？** [ ] 是 [ ] 否
```

你答"是"后，AI 会协助你写这个新 skill 到 `~/.claude/skills/analyze-account/`。

---

## 6. 定时自动跑（可选进阶）

初期建议**手动触发**，让你对 AI 产出建立信任。稳定运行 3-4 周后再考虑定时：

Claude Code 有 `schedule` skill 支持 cron。在对话里说：

> 用 schedule skill 每周一早 9:05 跑 obsidian-vault-diagnose

AI 会帮你配置好。同理可以配：

- 每日 23:07 跑 digest（错开整点避免 API 拥堵）
- 每月第一周一早 9:15 跑 memory consolidate

---

## 7. 关闭/回滚某条 Pipeline

想暂停某条 Pipeline？有两种办法：

### 方式 A：禁用 skill
```bash
mv ~/.claude/skills/obsidian-vault-digest ~/.claude/skills/obsidian-vault-digest.disabled
```

### 方式 B：删除所有 AI 产出
```bash
cd "你的vault"
# ⚠️ 不可逆，确认后再跑
rm -rf 03-Resources/_auto-digests/*
rm -rf 99-System/AI-Reports/*
```

所有 AI 产出都在这两个目录。用户笔记完全不受影响，这就是"可逆痕迹"设计的意义。

---

## 8. 路径参数化说明（进阶）

本仓库的 skill 里 vault 路径用 `<VAULT_ROOT>` 占位符。你也可以改成环境变量方式：

```bash
# ~/.zshrc 或 ~/.bashrc
export OBSIDIAN_VAULT_ROOT="/path/to/your/vault"
```

然后把 skill 里的 `<VAULT_ROOT>` 替换成 `$OBSIDIAN_VAULT_ROOT`，在 skill 内 shell 命令里统一用变量。这样多台机器部署更干净。

---

**下一步** → [05 · Memory 长期记忆](05-memory.md)
