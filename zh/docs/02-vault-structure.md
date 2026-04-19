# 02 · Vault 结构搭建

> 本文做两件事：① 解释每个分区的"语义契约"；② 给你可以直接复制的 mkdir 命令。

---

## 1. 整体设计：PARA+ × SECI

本系统基于 [PARA 方法](https://fortelabs.com/blog/para/)（Projects / Areas / Resources / Archive）做了扩展，加入 SECI 流水线所需的分区。

### 完整分区清单

```
YourVault/
├── 00-Inbox/               # 未消化原料池（入口 1）
│   ├── Cubox/                 # Cubox 插件同步目标
│   ├── _from-telegram/        # Telegram 入口（可选）
│   └── _processed/            # AI 处理完的原料归档
│
├── 01-Projects/            # 进行中的项目（有明确目标和截止）
├── 02-Areas/               # 长期负责的领域（持续关注，无截止）
├── 03-Resources/           # 参考资料
│   └── _auto-digests/         # ★ AI 写 digest 的唯一位置 ★
│       └── YYYY-MM/           # 按月份分子目录
│
├── 04-Archive/             # 已归档
├── 05-Externalization/     # 你自己写的外化笔记（SECI 发动机）
├── 06-Research/            # 正在研究的主题
├── 07-Knowledge/           # 你用自己的话写的知识卡片（内化产物）
├── 08-Plans/               # 行动计划
│
├── 50-Templates/           # Templater 模板
├── 90-Daily/               # 每日笔记
├── 99-System/              # 系统文档 + AI 产出
│   ├── AI-Reports/            # ★ AI 写周度报告的唯一位置 ★
│   ├── Bases/                 # Dataview / Bases 查询文件（可选）
│   └── Docs/                  # 你自己的系统文档（可选）
│
├── Attachments/            # 图片、PDF 等附件
├── Clippings/              # Obsidian 官方 Web Clipper 剪藏目标（入口 2）
└── Knowledge Dashboard.md  # 主 MOC 入口
```

### 每个分区的语义契约

| 分区 | 它里面**应该**是什么 | 它里面**不应该**是什么 |
|---|---|---|
| `00-Inbox/` | 从外部来的、未消化的原料 | 你自己写的笔记、已整理好的内容 |
| `01-Projects/` | 有明确目标和截止的项目 | 长期负责的领域（那是 Areas） |
| `02-Areas/` | 长期关注的领域 MOC 和手册 | 临时收集的资料 |
| `03-Resources/` | 参考资料（别人的知识） | 你自己的想法和总结 |
| `03-Resources/_auto-digests/` | **AI 产出的 digest** | 你自己写的笔记（严禁） |
| `04-Archive/` | 完成项目 / 过时笔记 | 还活着的内容 |
| `05-Externalization/` | **你自己的外化产出**（灵感、联想、复盘） | AI 写的东西（严禁） |
| `06-Research/` | 正在研究的主题（Research Notes） | 短期资料 |
| `07-Knowledge/` | **你用自己的话写的**知识卡片 | 摘抄、引用 |
| `50-Templates/` | 模板（.md 文件，含 Templater 占位符） | 实际笔记 |
| `90-Daily/` | 每日笔记 | 其他 |
| `99-System/` | 系统元数据、AI 报告、Dataview 定义 | 内容笔记 |
| `Attachments/` | 附件二进制 | .md 文件 |
| `Clippings/` | **Obsidian Web Clipper 原产物** | 你自己写的 |

**关键契约**：AI 只能写进两个位置 —— `03-Resources/_auto-digests/` 和 `99-System/AI-Reports/`。其他所有目录的写入权都归你。

---

## 2. 一键搭建新 vault

### 方式 A：在 Obsidian 里建（推荐新手）

1. 打开 Obsidian → Create new vault → 命名、存储位置确定
2. 不要关 Obsidian，直接在它的文件栏右键 → New folder，依次建：

```
00-Inbox
01-Projects
02-Areas
03-Resources
04-Archive
05-Externalization
06-Research
07-Knowledge
08-Plans
50-Templates
90-Daily
99-System
Attachments
Clippings
```

3. 再进入 `00-Inbox/`、`03-Resources/`、`99-System/` 里新建子文件夹（见下面命令行方式的清单）

### 方式 B：命令行一键建（推荐老手）

在终端跑：

```bash
# 先 cd 到你 vault 的父目录，然后替换 MyVault 为你想要的名字
export VAULT_NAME="MyVault"
mkdir -p "$VAULT_NAME"/{00-Inbox/{Cubox,_from-telegram,_processed},01-Projects,02-Areas,03-Resources/_auto-digests,04-Archive,05-Externalization,06-Research,07-Knowledge,08-Plans,50-Templates,90-Daily,99-System/{AI-Reports,Bases,Docs},Attachments,Clippings}

# 创建初始 README 作为占位，避免 git 追踪空目录问题（如果你 vault 是 git 仓库）
find "$VAULT_NAME" -type d -empty -exec touch {}/.gitkeep \;

# 验证
ls -R "$VAULT_NAME" | head -30
```

然后在 Obsidian 里 "Open folder as vault"，选这个目录。

---

## 3. 把你已有的 vault 改造成这套结构

如果你已经在用 Obsidian，不必推倒重来。按以下顺序：

### 3.1 先加新分区，不动旧内容

```bash
cd "你的vault路径"
mkdir -p 00-Inbox/{Cubox,_from-telegram,_processed}
mkdir -p 03-Resources/_auto-digests
mkdir -p 99-System/AI-Reports
```

### 3.2 把旧分区映射到新语义

| 你原来的叫法 | 映射到 | 做法 |
|---|---|---|
| `Inbox/` | `00-Inbox/` | 重命名即可 |
| `Projects/` 或 `进行中/` | `01-Projects/` | 重命名 |
| `Permanent/` 或 `常青/` | `07-Knowledge/` | 重命名 |
| `Fleeting/` 或 `灵感/` | `05-Externalization/` | 重命名 |
| `Reference/` 或 `资料/` | `03-Resources/` | 重命名 |
| `Areas/` | `02-Areas/` | 重命名 |
| `Archive/` | `04-Archive/` | 重命名 |

用 Obsidian 的 "Rename folder"（Obsidian 会自动更新所有 wikilink，不用担心链接失效）。

### 3.3 旧笔记的处理

- **不要批量移动**，让新笔记按新结构进，旧笔记保留原位
- 每周 diagnose 会发现"活跃但不在新结构里"的旧笔记，按建议移动就行
- 超过 6 个月没动的直接归到 `04-Archive/`

---

## 4. 建立 Knowledge Dashboard（MOC）

在 vault 根目录建 `Knowledge Dashboard.md`，粘贴以下骨架（根据 Dataview 语法）：

````markdown
---
tags:
  - dashboard
  - MOC
---

# Knowledge Dashboard

## 本周新 digest（AI 产出）
```dataview
TABLE area AS "领域", source_type AS "来源", date AS "日期"
FROM "03-Resources/_auto-digests"
WHERE date >= date(today) - dur(7 days)
SORT date DESC
```

## 最近知识卡片（你自己写的）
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

## 孤岛笔记（0 出链）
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

保存后打开 Preview 模式，应该看到几个空表格（因为你还没开始用 Pipeline）。Pipeline 跑起来后自动填充。

---

## 5. 按你的领域定制 Area 清单

`02-Areas/` 是你**长期关注**的领域。这决定了 AI 消化 Inbox 时的分类标签。

建议每个 Area 建一个子目录 + 一个 README.md 作为 MOC：

```
02-Areas/
├── 摄影/
│   └── README.md
├── 编程/
│   └── README.md
├── 健身/
│   └── README.md
└── ...
```

README 骨架（粘贴进 `02-Areas/摄影/README.md`）：

```markdown
---
tags: [area, photography, MOC]
created: 2026-04-16
updated: 2026-04-16
---

# 摄影

> 这个领域我关注什么、在学什么、有哪些正在消化的主题。

## 核心主题
- [[构图基础]]
- [[灯光语言]]
- ...

## 进行中的外化
- [[05-Externalization/废片诊断|废片诊断]]

## 相关项目
- [[01-Projects/摄影课程/README|摄影课程]]
```

**关键**：Area README 是这个领域的"枢纽页"——它必须含 wikilink 到相关的 knowledge-card 和 externalization。如果 README 没有任何 wikilink，Pipeline C 会把它标为"孤岛枢纽"，因为这个枢纽其实没有连接任何东西。

---

## 6. 验证 vault 结构

```bash
cd "你的vault"
tree -L 2 -I 'Attachments|.obsidian|.trash' | head -40
```

应该看到层次清晰的分区树。

打开 `Knowledge Dashboard.md`，Preview 模式应该看到所有 Dataview 查询都工作（没有红色错误），虽然表格都空着——这就对了，我们还没开始跑 Pipeline。

---

**下一步** → [03 · 模板系统](03-templates.md)
