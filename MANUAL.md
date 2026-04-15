# 完整系统说明书：从零搭建你的 Obsidian 自动成长系统

> 一份线性教程。戴上耳机，从第一行读到最后一行。如果你照做，**约 45-60 分钟**可以从"什么都没有"到"系统跑起来、出第一份周报"。
>
> 深度话题会跳链到 [`docs/`](docs/) 下的专题文档——**读本手册你不需要点开它们**，完全按本页走就能跑起来。

---

## 目录

1. [你读完这份会得到什么](#1-你读完这份会得到什么)
2. [这份手册适合谁](#2-这份手册适合谁)
3. [核心理解：为什么这么设计](#3-核心理解为什么这么设计)
4. [动手搭建（45 分钟）](#4-动手搭建45-分钟)
5. [首次使用（15 分钟）](#5-首次使用15-分钟)
6. [日常怎么用](#6-日常怎么用)
7. [信号与调优](#7-信号与调优)
8. [故障时怎么办](#8-故障时怎么办)
9. [进阶与延伸](#9-进阶与延伸)

---

## 1. 你读完这份会得到什么

- 一个跑得起来的 **自动成长型 Obsidian 知识系统**
- **AI 每天消化** Cubox / Web Clipper 的剪藏，产出结构化笔记并和你已有笔记互链
- **AI 每周诊断** vault 健康度，告诉你哪些笔记是孤岛、哪些主题反复出现、哪些值得升级
- **AI 永远不越界**——它只写自己的隔离区，你的笔记区它碰不了
- 系统**可以复制**给别人，也可以**完全关掉**，不留后遗症

**耗时**：
- 纯读这份文档：20 分钟
- 跟着做到"系统跑起来"：45-60 分钟
- 学会日常使用节奏：第 2-3 周自然就熟了

---

## 2. 这份手册适合谁

### ✅ 你是这些人之一就往下读

- **知识管理小白**：从没用过 Obsidian，但想建一个能长期活下去的第二大脑
- **Obsidian 老用户**：vault 已经 500+ 笔记但变成了垃圾场，想上 AI 救活它
- **折腾过 AI**：试过 ChatGPT 整理笔记但失望过
- **重度剪藏者**：每天收藏十几篇，绝大多数没回看过

### ❌ 这些人跳过

- 只需要"更快的搜索" → 用 Notion AI 或 Smart Connections 更划算
- 不愿意每周花 30 分钟审阅 → 系统 2 周后会死
- 希望 AI 代写观点 → 本系统**被设计成不这样做**，换个工具吧

---

## 3. 核心理解：为什么这么设计

> 💡 老手可跳到 [#4 动手搭建](#4-动手搭建45-分钟)。小白读完这一节再动手，会少踩坑。

### 3.1 一句话定位

这套系统让 AI **只做组合化**（把别人的资料重组成你能用的摘要），**不做外化和内化**（那两件事是你自己的）。所以你永远握着方向盘。

### 3.2 SECI 模型：AI 边界的哲学根据

野中郁次郎的知识转化四阶段：

```mermaid
flowchart TB
    subgraph AI["🤖 AI 的职责"]
        C["<b>组合化</b><br/>显性 → 显性<br/>整理、摘要、分类"]
    end
    subgraph USER["👤 你的职责"]
        S["<b>共同化</b><br/>默会 → 默会<br/>与人交流"]
        E["<b>外化</b><br/>默会 → 显性<br/>把直觉写出来"]
        I["<b>内化</b><br/>显性 → 默会<br/>规则用到实践"]
    end
    S --> E
    E --> C
    C --> I
    I --> S

    classDef aiStyle fill:#e3f2fd,stroke:#1976d2,stroke-width:2px
    classDef userStyle fill:#fff3e0,stroke:#f57c00,stroke-width:2px
    class AI,C aiStyle
    class USER,S,E,I userStyle
```

**一句话**：AI 帮你消化别人的东西，你负责把默会写成显性、把规则用进实践。

### 3.3 两条不可动摇的硬约束

> 系统之所以能信任，全靠这两条。违反任一条系统就崩。

**硬约束 A：可逆痕迹**
AI 写的每一个文件都必须：
1. 文件名带 `[agent]-` 前缀
2. frontmatter 里有 `produced_by: agent` 字段
3. 只能写进两个隔离 folder：`03-Resources/_auto-digests/` 和 `99-System/AI-Reports/`

**硬约束 B：防套话阀门**
AI 产出一篇 auto-digest 之前，**必须**先 grep vault 找到至少 1 条真实已有笔记，作为 wikilink 写进产出。找不到 → 降级为"纯收藏"，不写 digest。

> 这两条的实际效果：如果某天你后悔了，`rm -rf 03-Resources/_auto-digests 99-System/AI-Reports` 一句，所有 AI 痕迹消失，你的笔记完全不受影响。

### 3.4 架构总览

```mermaid
flowchart LR
    subgraph SRC["📥 多入口"]
        S1[Cubox]
        S2[Web Clipper]
        S3[Telegram]
    end
    subgraph INB["🗂️ 原料池"]
        I1["00-Inbox/Cubox/"]
        I2["Clippings/"]
        I3["_from-telegram/"]
    end
    subgraph AI["🤖 三条 Pipeline"]
        PA["Pipeline A<br/>digest"]
        PC["Pipeline C<br/>diagnose"]
        PD["Pipeline D<br/>skill-harvest"]
    end
    subgraph OUT["🔒 AI 产出区"]
        O1["_auto-digests/"]
        O2["AI-Reports/"]
    end
    subgraph USR["👤 你的区 (AI 禁入)"]
        U1["07-Knowledge/"]
        U2["05-Externalization/"]
    end
    MEM[("🧠 Memory<br/>跨 session 记忆")]

    S1-->I1
    S2-->I2
    S3-->I3
    INB-->PA-->O1
    PC-->O2
    O1-.手动升级.->U1
    O2-.手动触发.->U2
    MEM-.->AI

    classDef aiBox fill:#e3f2fd
    classDef userBox fill:#fff3e0
    class OUT,AI aiBox
    class USR userBox
```

记住三件事就够了：
- **三条 Pipeline**：A 消化 Inbox、C 周度诊断、D 收割技能
- **两个产出区**：AI 只写这两个 folder，别的碰不了
- **一条 Memory 线**：AI 跨 session 记住你是谁

---

## 4. 动手搭建（45 分钟）

### 4.1 前置条件

在开始前你需要有：

- [ ] 一台能装软件的电脑（Mac / Windows / Linux 都行，本手册以 Mac 为例）
- [ ] 能联网
- [ ] Anthropic 账号（付费 Claude Pro / Max / API 任一；没有就去 https://claude.ai 注册）
- [ ] GitHub 账号（可选，用于仓库托管）

---

### 4.2 Step 1：装 Obsidian（5 分钟）

1. 打开 https://obsidian.md/download
2. 下载你系统对应的版本，装上
3. **首次启动**：
   - 选 "Create new vault"
   - 命名为你喜欢的名字（英文，如 `MyVault`，**别用中文**——会让后续 shell 命令麻烦）
   - 存储位置：
     - **Mac**：选 iCloud Drive 下的 `iCloud Drive/Obsidian/` 里（或者任何 iCloud 目录），可多设备同步
     - **Windows**：建议 `~/Documents/Obsidian/` 或 OneDrive
     - **Linux**：`~/Obsidian/`

**记住 vault 的绝对路径**。下面我们会反复用到，用环境变量 `$VAULT` 记起来：

```bash
# Mac + iCloud 示例
export VAULT="$HOME/Library/Mobile Documents/iCloud~md~obsidian/Documents/MyVault"

# 本地示例
# export VAULT="$HOME/Obsidian/MyVault"

# 验证
ls "$VAULT"
```

> ⚠️ iCloud 路径含空格，以后所有命令必须用双引号 `"$VAULT"`，不要光写 `$VAULT`。

---

### 4.3 Step 2：装 Claude Code（5 分钟）

1. 打开 https://claude.com/claude-code
2. 按页面说明装 CLI（通常是 `npm install -g @anthropic-ai/claude-code` 或类似）
3. 装完验证：

```bash
claude --version
```

应该看到版本号。第一次运行 `claude` 会要求登录 Anthropic 账号。

> 💡 **理解 Claude Code 的"项目"概念**：你在哪个目录运行 `claude`，它就把记忆和历史存到 `~/.claude/projects/<hash>/` 下（目录路径被哈希化）。后面 Memory 步骤会用到这个事实。

---

### 4.4 Step 3：装 Obsidian 插件（10 分钟）

打开 Obsidian，**Settings → Community plugins → Turn on community plugins**，然后点 **Browse**：

- [ ] 搜 **Templater**（作者 SilentVoid），装，开启
- [ ] 搜 **Dataview**（作者 Michael Brenan），装，开启

配置 Templater：
- Settings → Templater
- **Template folder location**：先填 `50-Templates`（等会儿我们建这个目录）
- 勾选 **Trigger Templater on new file creation** ← 关键！

配置 Dataview：
- Settings → Dataview
- 勾选 **Enable JavaScript Queries**

**装 Obsidian 官方 Web Clipper**（网页剪藏）：

1. 打开 https://obsidian.md/clipper
2. 装对应浏览器扩展（Chrome / Firefox / Safari）
3. 在扩展设置里：
   - Vault：选你的 MyVault
   - 保存路径：`Clippings/`
   - 保留 frontmatter 字段 `source`、`author`、`published`

---

### 4.5 Step 4：建 vault 分区（5 分钟）

在终端跑这一段（一次性建好 14 个目录）：

```bash
# 确认 $VAULT 已设置
echo "Building in: $VAULT"

mkdir -p "$VAULT"/{00-Inbox/{Cubox,_from-telegram,_processed},01-Projects,02-Areas,03-Resources/_auto-digests,04-Archive,05-Externalization,06-Research,07-Knowledge,08-Plans,50-Templates,90-Daily,99-System/{AI-Reports,Bases,Docs},Attachments,Clippings}

# 验证
ls "$VAULT" | head -20
```

应该看到 14 个分区目录。

**语义速查**（只记这张表就够了）：

| 分区 | 谁写 | 写什么 |
|---|---|---|
| `00-Inbox/` | 插件 + 你 | 未消化原料 |
| `01-Projects/` | 你 | 进行中的项目 |
| `02-Areas/` | 你 | 长期领域 |
| `03-Resources/` | 你 | 参考资料 |
| `03-Resources/_auto-digests/` | **AI** | auto-digest 产出 |
| `04-Archive/` | 你 | 归档 |
| `05-Externalization/` | **你（AI 禁入）** | 外化笔记 |
| `06-Research/` | 你 | 研究主题 |
| `07-Knowledge/` | **你（AI 禁入）** | 知识卡片 |
| `50-Templates/` | 你 | 模板 |
| `90-Daily/` | 你 | 每日笔记 |
| `99-System/AI-Reports/` | **AI** | 周度报告 |
| `Clippings/` | 插件 | Web Clipper 产物 |

---

### 4.6 Step 5：Clone obsidianallmylife 仓库（2 分钟）

```bash
cd ~
mkdir -p Projects && cd Projects
git clone https://github.com/YOUR_GITHUB_USER/obsidianallmylife.git
cd obsidianallmylife
ls
```

> 如果还没 push 到 GitHub，直接用本手册所在的仓库路径即可。

你应该看到：
```
README.md  LICENSE  docs/  skills/  templates/  memory-templates/  MANUAL.md
```

---

### 4.7 Step 6：拷贝模板到 vault（2 分钟）

```bash
cp templates/*.md "$VAULT/50-Templates/"

# 验证
ls "$VAULT/50-Templates/"
```

应该看到四个文件：
- `tpl-auto-digest.md`（AI 用）
- `tpl-knowledge-card.md`（你用）
- `tpl-cross-domain.md`（你用）
- `tpl-ai-weekly-report.md`（AI 用）

> 💡 **定制点**：现在打开 `$VAULT/50-Templates/tpl-auto-digest.md`，frontmatter 里 `area` 字段注释写着"从你的 Area 清单里选一个"。改成你自己的领域列表，比如：
> ```yaml
> area: <!-- 编程 / 摄影 / 写作 / 健身 / 投资 / ... -->
> ```

---

### 4.8 Step 7：装 skill + 替换路径（5 分钟）

```bash
# 确认目录
mkdir -p ~/.claude/skills

# 拷贝 3 个 skill
cp -R skills/obsidian-vault-diagnose ~/.claude/skills/
cp -R skills/obsidian-vault-digest ~/.claude/skills/
cp -R skills/obsidian-skill-harvest ~/.claude/skills/

# 一键替换 <VAULT_ROOT> 占位符为你的真实路径
for s in obsidian-vault-diagnose obsidian-vault-digest obsidian-skill-harvest; do
  sed -i.bak "s|<VAULT_ROOT>|$VAULT|g" ~/.claude/skills/$s/SKILL.md
  rm ~/.claude/skills/$s/SKILL.md.bak
done

# 验证所有占位符都被替换
grep -l "<VAULT_ROOT>" ~/.claude/skills/obsidian-*/SKILL.md 2>/dev/null && echo "⚠️ 还有占位符" || echo "✅ 全部替换完成"
```

---

### 4.9 Step 8：建 Memory 文件（8 分钟）

这一步让 AI 跨 session 记住"你是谁、vault 结构、AI 边界"。

**第一步：找到你项目的 memory 目录**。在哪个目录启动 Claude Code 就是哪个项目。建议选一个你日常工作目录，比如 `~/Documents/Work`。这就是本系统的"项目身份"。

```bash
# 以 ~/Documents/Work 为例，你可以换
export WORKDIR="$HOME/Documents/Work"
mkdir -p "$WORKDIR"
cd "$WORKDIR"

# 启动一次 Claude Code，让它创建对应的 projects 目录
echo "exit" | claude || true
cd -

# 找到对应的 memory 目录
# 路径转换规则：所有 / 替换成 -
export PROJECT_HASH=$(echo "$WORKDIR" | sed 's|/|-|g')
export MEM_DIR="$HOME/.claude/projects/$PROJECT_HASH/memory"
mkdir -p "$MEM_DIR"
echo "Memory dir: $MEM_DIR"
```

**第二步：拷模板进去**：

```bash
cp memory-templates/*.md "$MEM_DIR/"
ls "$MEM_DIR"
```

你会看到 6 个文件：MEMORY.md 索引 + 5 个 memory 条目。

**第三步：按你自己填空**：

打开每个文件，按模板里的占位符填你的信息。重点填这两个：

- `$MEM_DIR/project_vault_structure.md`：把 `<VAULT_ROOT>` 替换成你的 vault 路径
  ```bash
  sed -i.bak "s|<VAULT_ROOT>|$VAULT|g" "$MEM_DIR/project_vault_structure.md"
  sed -i.bak "s|<VAULT_ROOT>|$VAULT|g" "$MEM_DIR/reference_obsidian_paths.md"
  rm "$MEM_DIR"/*.bak
  ```
- `$MEM_DIR/project_active_focus.md`：手动编辑，填你这个月在忙什么（2-3 个主业领域、正在进行的项目、本月关注）

---

### 4.10 Step 9：建 Knowledge Dashboard（3 分钟）

在 vault 根目录建 `Knowledge Dashboard.md`，粘这个骨架：

````markdown
---
tags: [dashboard, MOC]
---

# Knowledge Dashboard

## 本周 AI 产出
```dataview
TABLE area AS "领域", source_type AS "来源", date AS "日期"
FROM "03-Resources/_auto-digests"
WHERE date >= date(today) - dur(7 days)
SORT date DESC
```

## 最近知识卡片
```dataview
TABLE area AS "领域", date AS "日期"
FROM "07-Knowledge"
WHERE type = "wiki"
SORT date DESC
LIMIT 15
```

## 本周外化产出
```dataview
TABLE type AS "类型", date AS "日期"
FROM "05-Externalization"
WHERE date >= date(today) - dur(7 days)
SORT date DESC
```

## 孤岛笔记清单
```dataview
LIST
FROM "02-Areas" OR "07-Knowledge"
WHERE length(file.outlinks) = 0
LIMIT 10
```

## 进行中的项目
```dataview
TABLE status AS "状态", due AS "截止"
FROM "01-Projects"
WHERE status = "active"
SORT due ASC
```

## AI 周报索引
![[99-System/AI-Reports/_index]]
````

在 Obsidian 里打开，切到 **Preview 模式**（Cmd/Ctrl + E）。你应该看到几个空表格——因为还没开始用——这就对了。

---

### 4.11 ✅ 搭建验证清单

逐项核对，所有勾选才算搭完：

- [ ] `ls "$VAULT"` 显示 14 个分区目录
- [ ] `ls "$VAULT/50-Templates/"` 有 4 个模板
- [ ] `ls ~/.claude/skills/ | grep obsidian` 显示至少 3 个 skill
- [ ] `grep -l "<VAULT_ROOT>" ~/.claude/skills/obsidian-*/SKILL.md` 返回空（占位符都替换了）
- [ ] `ls "$MEM_DIR"` 显示 6 个 memory 文件
- [ ] Obsidian 里打开 `Knowledge Dashboard.md`，Preview 模式无红色错误
- [ ] Obsidian 里新建笔记，有 Templater 菜单

全勾 → 环境就位，进入首次使用。

---

## 5. 首次使用（15 分钟）

### 5.1 跑第一次 diagnose（Pipeline C）

1. 在终端 `cd "$WORKDIR"`（重要！必须在建了 memory 的那个项目目录里起 claude）
2. 运行 `claude`
3. 在对话里直接说：

   > **跑一次 diagnose**

4. AI 应该响应 "Launching skill: obsidian-vault-diagnose..."，然后用 3-5 分钟扫 vault、落一份报告到 `$VAULT/99-System/AI-Reports/YYYY-[W]WW.md`

**如果触发不了**（AI 说"我不知道这个 skill"）：

- 退出 claude，重启：`exit` 然后再 `claude`
- 确认 SKILL.md 文件确实存在且 frontmatter 完整：`head -5 ~/.claude/skills/obsidian-vault-diagnose/SKILL.md`

**看报告**：

打开生成的 `YYYY-[W]WW.md`，重点看两块：

1. **孤岛笔记清单**：如果你是**新 vault**，几乎所有笔记都会被标为孤岛，这正常
2. **建议双链**：对于新 vault 可能是空的，因为笔记太少凑不出对。等 vault 长到 30+ 篇才真正派用场。

**新 vault 跑 diagnose 的价值**其实是"让你看见系统真的工作了"，而不是立刻产出深刻洞察。

---

### 5.2 喂第一条原料

打开浏览器，用 Obsidian Web Clipper 扩展剪藏 **一篇你今天想读的文章**。

文件会自动出现在 `$VAULT/Clippings/` 里。

---

### 5.3 跑 Pipeline A 消化它

回到 claude 对话，说：

> **digest 1 条 Clippings**

AI 会：

1. 扫 `Clippings/` 找 frontmatter 里没 `status: digested` 的文件
2. 读原文 + frontmatter
3. 分诊：🌱值得处理 / 📌纯收藏 / 🗑️噪音
4. 若🌱档：grep vault 找相关已有笔记（可能找不到，新 vault 很小）
5. 找到 → 产出 `[agent]-xxx.md` 到 `03-Resources/_auto-digests/YYYY-MM/`
6. 找不到 → 降级为📌纯收藏（不产出 digest）
7. 原文件加 `status: digested`

**看结果**：

```bash
ls "$VAULT/03-Resources/_auto-digests/"
```

如果有 YYYY-MM 目录 → 打开里面的 `[agent]-*.md`，看第一个 AI 产出长什么样。

---

### 5.4 解读第一份 digest

打开任意一篇 `[agent]-*.md`，应该看到：

```yaml
---
type: auto-digest
date: 2026-04-16
area: 某领域
source: 原文 URL
produced_by: agent            # ← 可逆痕迹
seci: 组合化                  # ← SECI 标记
tags: [auto-digest, resource]
---

# 标题

## 原文链接
## 为什么值得看
## 精华摘要
- ...

## 可能的外化方向
- 可以做一次 tpl-cross-domain 连接 [[某笔记]] 和 ...   ← 这里必须有真实 wikilink
```

**关键验证**：把"可能的外化方向"里的 wikilink 名字抄到 Obsidian 搜索栏，确认目标笔记真的存在。如果存在 → 防套话阀门工作正常。如果不存在 → 报告 Issue，这是硬约束被违反。

---

## 6. 日常怎么用

### 6.1 每天（10 分钟）

- **早上 1 分钟**：Obsidian 新建 `90-Daily/YYYY-MM-DD.md`，写今日聚焦 1-3 条
- **中午 5 分钟**：`claude` 里说 "digest 5 条"，AI 处理 5 条 Inbox
- **晚上 3 分钟（可选）**：有灵感时用 `tpl-cross-domain` 或 `tpl-knowledge-card` 新建一篇**自己写**的笔记（每周至少 3 篇外化是健康信号）

### 6.2 每周（30 分钟）

- **周一早 15 分钟**：`claude` 里说 "跑一次 diagnose"，读新产出的周报
- **周一中 15 分钟**：按周报建议执行：
  - 升级候选里挑 1-2 条 → 在 `07-Knowledge/` 新建 knowledge-card（**用你自己的话**重写，严禁复制粘贴原 digest）
  - 跨域联想候选里挑 0-1 条 → 在 `05-Externalization/` 新建 cross-domain
  - 价值低的 digest 批量删（反正 AI 下周还会产新的）
  - 报告里的建议双链 → 到对应笔记加 `[[]]`

### 6.3 每月（1 小时）

- **月初 30 分钟**：更新 `project_active_focus.md`（本月新项目/结束项目/新关注），跑一次 memory consolidate
- **月中自查 15 分钟**：Dashboard 看三个数字
  - 新 knowledge-card 数（目标 ≥ 5）
  - 新外化产出数（目标 ≥ 12）
  - AI digest 引用率（目标 > 10%）

---

## 7. 信号与调优

### 7.1 系统健康的信号

- 每周都有打开周报的冲动
- 每月 knowledge-card 稳定 ≥ 5 张
- 外化笔记每周 ≥ 3 篇
- AI digest 引用率（30 天）> 10%
- 删除率 < 30%

### 7.2 该调整的信号

| 现象 | 意思 | 怎么办 |
|---|---|---|
| digest 删除率 > 50%（2 周持续） | AI 产出太水 | 调 `obsidian-vault-digest/SKILL.md` 的 prompt，收紧"值得处理"阈值 |
| 周报里一堆空洞双链建议 | 没触发 grep 证据 | 给 AI 发反馈："未来所有双链建议必须附两处真实文本片段" |
| 你连续 2 周没打开 Dashboard | 查询可能错了 / 关注点变了 | 重新设计 Dashboard |
| 每次对话都要解释 vault 结构 | Memory 没加载 | 检查 `$MEM_DIR/MEMORY.md` 是否存在 |

### 7.3 该关闭的信号

- 你打开 Obsidian 有压力 → **立刻简化**（关某条 Pipeline、减入口、删分区都行）
- 3 个月没升级任何 digest 为 knowledge-card → Pipeline A 对你个人无价值，关掉
- 全部产出都让你心烦 → 整套关掉也完全 OK：
  ```bash
  # 禁用 skill
  mv ~/.claude/skills/obsidian-vault-digest ~/.claude/skills/obsidian-vault-digest.disabled
  # 可选：清空所有 AI 产出
  rm -rf "$VAULT/03-Resources/_auto-digests" "$VAULT/99-System/AI-Reports"
  ```
  你的笔记毫发无损。这就是可逆痕迹设计的意义。

---

## 8. 故障时怎么办

按症状索引，直接 Ctrl+F 搜关键词。

**"skill 没被识别"** → 重启 claude；确认 `head -5 ~/.claude/skills/xxx/SKILL.md` 有 name 和 description

**"digest wikilink 是假的"** → Pipeline A 的防套话阀门失效。检查 `obsidian-vault-digest/SKILL.md` 里"Step 4 防套话阀门"章节是否完整，补回来

**"AI 改了我的笔记！"** → 这**违反硬约束**，不应发生。立即 `mv ~/.claude/skills/obsidian-vault-digest ~/.claude/skills/obsidian-vault-digest.disabled`，检查 SKILL.md 里是否不小心写了允许修改用户笔记的指令

**"Dataview 查询不显示"** → 路径是否带双引号（`FROM "03-Resources"`）；字段大小写是否一致

**"新笔记不自动套模板"** → Settings → Templater → Template folder location 填对 + 勾选 Trigger Templater on new file creation

**"中文/空格路径 shell 报错"** → 所有 shell 命令里必须 `"$VAULT"` 带双引号

**"iCloud 同步冲突"** → Obsidian 会生成 `conflict-*.md` 文件，手动合并；长期只在一台机器跑 Pipeline

更多专题排障见 [docs/08-troubleshooting.md](docs/08-troubleshooting.md)。

---

## 9. 进阶与延伸

搭完跑稳 2-3 周后，可以延伸这些方向：

### 9.1 多入口扩展

让 Telegram / Cubox / RSS / Newsletter 都能抛素材给系统。

- **Telegram**：随手抛灵感，第二天 vault 里就有 digest
- **Cubox**：跨平台剪藏的最佳补充
- **RSS**：订阅 newsletter / blog

详见 [docs/06-multi-entry.md](docs/06-multi-entry.md)。

### 9.2 定时任务

让 Pipeline C 每周一自动跑、Pipeline A 每晚跑，不用手动触发。

在 claude 对话里说：
> 用 schedule skill 每周一早 9:05 跑 obsidian-vault-diagnose

详见 [docs/04-pipelines.md](docs/04-pipelines.md) 第 6 节。

### 9.3 Skill 自动生长（Pipeline D）

系统用 3-4 周后，跑 `skill harvest`。AI 会发现"你又让我做 X 了"，建议把 X 固化成新 skill。

详见 [docs/04-pipelines.md](docs/04-pipelines.md) 第 5 节。

### 9.4 按你的风格深度定制

- 改 area 清单（`tpl-auto-digest.md` frontmatter）
- 改分区命名（如果你不喜欢 `02-Areas` 这种数字前缀）
- 加新 Pipeline（比如专门的"小红书选题采集 pipeline"）

详见 [docs/02-vault-structure.md](docs/02-vault-structure.md) 第 3 节"改造已有 vault"。

---

## 附录 A：专题文档索引

本手册只覆盖主干路径。每个环节的深度文档在 [docs/](docs/)：

| 文档 | 你什么时候需要读 |
|---|---|
| [00 · 哲学与设计](docs/00-philosophy-and-design.md) | 想完整理解"为什么这么设计"时 |
| [01 · 环境准备](docs/01-environment-setup.md) | 装插件遇到细节问题时 |
| [02 · Vault 结构搭建](docs/02-vault-structure.md) | 想改造已有 vault / 定制分区时 |
| [03 · 模板系统](docs/03-templates.md) | 想改模板字段、加新类型时 |
| [04 · Pipeline 部署](docs/04-pipelines.md) | 想调 prompt / 上定时 / 关 Pipeline 时 |
| [05 · Memory 长期记忆](docs/05-memory.md) | 想深度理解 Memory 机制时 |
| [06 · 多入口扩展](docs/06-multi-entry.md) | 想接新入口（Telegram / RSS）时 |
| [07 · 日常使用手册](docs/07-daily-usage.md) | 用了几周想优化节奏时 |
| [08 · 常见问题与排障](docs/08-troubleshooting.md) | 出问题时 |

---

## 附录 B：一键复刻脚本（纯参考）

> ⚠️ 脚本只作为"我已读懂每一步"的快捷替代。**不要跳过理解直接跑**，出问题你会不知道哪里错。

```bash
#!/bin/bash
set -e

# === 配置 ===
export VAULT="$HOME/Library/Mobile Documents/iCloud~md~obsidian/Documents/MyVault"  # 改这个
export WORKDIR="$HOME/Documents/Work"                                                 # 改这个
export REPO="$HOME/Projects/obsidianallmylife"                                        # clone 位置

# === 1. 建 vault 分区 ===
mkdir -p "$VAULT"/{00-Inbox/{Cubox,_from-telegram,_processed},01-Projects,02-Areas,03-Resources/_auto-digests,04-Archive,05-Externalization,06-Research,07-Knowledge,08-Plans,50-Templates,90-Daily,99-System/{AI-Reports,Bases,Docs},Attachments,Clippings}

# === 2. 确保 repo 在位 ===
mkdir -p "$(dirname "$REPO")"
[ -d "$REPO" ] || git clone https://github.com/YOUR_USER/obsidianallmylife.git "$REPO"
cd "$REPO"

# === 3. 拷模板 ===
cp templates/*.md "$VAULT/50-Templates/"

# === 4. 装 skill + 替换路径 ===
mkdir -p ~/.claude/skills
for s in obsidian-vault-diagnose obsidian-vault-digest obsidian-skill-harvest; do
  cp -R "skills/$s" ~/.claude/skills/
  sed -i.bak "s|<VAULT_ROOT>|$VAULT|g" ~/.claude/skills/$s/SKILL.md
  rm ~/.claude/skills/$s/SKILL.md.bak
done

# === 5. 建 memory ===
export PROJECT_HASH=$(echo "$WORKDIR" | sed 's|/|-|g')
export MEM_DIR="$HOME/.claude/projects/$PROJECT_HASH/memory"
mkdir -p "$WORKDIR" "$MEM_DIR"
cp memory-templates/*.md "$MEM_DIR/"
sed -i.bak "s|<VAULT_ROOT>|$VAULT|g" "$MEM_DIR"/{project_vault_structure,reference_obsidian_paths}.md
rm "$MEM_DIR"/*.bak

echo "✅ 搭建完成。接下来手动做两件事："
echo "   1. Obsidian 打开 $VAULT，装 Templater / Dataview / Web Clipper 插件"
echo "   2. 编辑 $MEM_DIR/project_active_focus.md 填你本月关注"
echo ""
echo "然后 cd $WORKDIR && claude，对话里说：跑一次 diagnose"
```

---

## 附录 C：保持信任的三条纪律

> 贴在冰箱上。

1. **可逆痕迹不妥协**：任何修改让 AI 能写入用户笔记区的 skill 改动，都要**立即回滚**
2. **AI 不代写直觉**：knowledge-card 和 cross-domain 只能由你写。发现 AI 代写了，删掉再写一遍
3. **每周审阅 30 分钟**：不审阅的系统会死。如果连续 3 周没打开周报，认真考虑关掉整套

---

**完。**

系统搭好后遇到任何问题，先问一句：**"我违反了这三条纪律里的哪条？"** —— 绝大多数问题都能在这里找到根源。

祝你的 vault 长得比你还快。
