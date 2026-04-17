# 01 · 环境准备

> 面向从未用过 Obsidian / Claude Code 的完全小白。
> 按顺序做，约 30-45 分钟。

---

## 概览

你需要装 5 个东西：

| # | 工具 | 干什么 | 是否必需 |
|---|---|---|---|
| 1 | **Obsidian** | 笔记主程序 | 必需 |
| 2 | **Claude Code** | 运行 AI skill 的 CLI | 必需 |
| 3 | Obsidian 插件：**Templater** | 让模板能填日期等动态值 | 必需 |
| 4 | Obsidian 插件：**Dataview** | 让你的 Dashboard 能动态查询 | 必需 |
| 5 | Obsidian 插件：**Web Clipper**（官方） | 网页剪藏直接进 vault | 强烈建议 |

可选加分项：**Cubox**（跨平台收藏） / **Obsidian CLI**（命令行操作 vault） / **Telegram MCP**（随时随地抛灵感）——这些在 [06 · 多入口扩展](06-multi-entry.md) 讲。

---

## 第 1 步：装 Obsidian

### macOS / Windows / Linux
访问 https://obsidian.md/download ，下载对应版本。

### iPad / iPhone / Android
在各自应用商店搜 "Obsidian"。

**首次打开时**：

- 选择 "Create new vault"
- 取个名字（建议英文，如 `MyVault`，避免中文路径踩坑）
- 存储位置：
  - **推荐 iCloud Drive**（macOS/iOS 用户，多设备同步免费）
  - 或 Dropbox / Google Drive / 本地
  - ⚠️ **不要**直接放在桌面或下载目录，容易误删

记住 vault 的**绝对路径**，后面所有配置都要用到。例如 macOS + iCloud：
```
/Users/YOUR_NAME/Library/Mobile Documents/iCloud~md~obsidian/Documents/MyVault/
```

---

## 第 2 步：装 Claude Code

访问 https://claude.com/claude-code 按说明装 CLI。

安装完后在终端验证：
```bash
claude --version
```

首次启动会要求登录 Anthropic 账号（付费 Pro / Max / API 任一都行）。

**Claude Code 的三个关键目录**（本系统会用到）：

```
~/.claude/                              # Claude Code 主目录
├── skills/                             # 第三方 skill 的落脚点 ← 我们会往这里装
├── projects/                           # 对话历史（按项目分）
│   └── <your-project-hash>/
│       ├── memory/                     # 长期记忆 ← 我们会往这里写
│       │   ├── MEMORY.md               # 索引
│       │   └── *.md                    # 各条记忆
│       └── *.jsonl                     # 对话记录
└── settings.json                       # 全局配置
```

**项目路径是什么**：Claude Code 把"你在哪个目录启动它"当作项目身份。比如你在 `~/Documents/Writing` 里跑 `claude`，它会把记忆和历史存在 `~/.claude/projects/-Users-YOUR_NAME-Documents-Writing/` 下（路径分隔符 `/` 被替换成 `-`）。

**本系统的建议项目位置**：你平时工作的目录。对我来说是 `~/Library/Mobile Documents/com~apple~CloudDocs/Workplace`，对你可能是 `~/Documents/Work`。这个目录不是 vault 本身，是你"日常 Claude Code 对话的 context"。

---

## 第 3 步：装 Obsidian 插件

在 Obsidian 里打开 **Settings → Community plugins → Turn on community plugins**。

然后点 **Browse**，依次搜索并安装：

### 3.1 Templater（必需）

- 搜 "Templater"，作者 SilentVoid
- 装完后开启
- Settings → Templater：
  - **Template folder location**: `50-Templates`（等你下一步建完 vault 结构后再填）
  - 勾选 "Trigger Templater on new file creation"（关键！否则新建笔记不会自动套模板）
  - 底部"Folder Templates"可以为不同文件夹指定默认模板，进阶用法

### 3.2 Dataview（必需）

- 搜 "Dataview"，作者 Michael Brenan
- 装完开启
- Settings → Dataview：
  - 勾选 "Enable JavaScript Queries"（高阶 Dashboard 会用到）
  - 其他保持默认

### 3.3 Web Clipper（官方，强烈建议）

官方 Web Clipper 是 Chrome / Firefox / Safari 扩展，不在 Obsidian 插件商店里。访问：

https://obsidian.md/clipper

装完扩展后配置：

- Clip location（默认保存目录）：选你的 vault → 目录填 `Clippings/`
- Template：选 Markdown，保留 frontmatter 里的 `source`、`author`、`published` 字段（Pipeline A 会用到）

以后你在任何网页点扩展图标，文章就直接进 vault 的 `Clippings/` 文件夹。

### 3.4 可选：Obsidian Web Clipper 的 Templates

在 Obsidian 网页剪藏器设置里，可以自定义 frontmatter。建议这样设置：

```yaml
---
title: "{{title}}"
source: "{{url}}"
author: "{{author}}"
published: "{{published}}"
created: "{{date}}"
type: clipping
tags: [clipping]
---
```

这样 Pipeline A 读它们时字段齐全。

---

## 第 4 步：（可选）装 Cubox

如果你有跨设备/跨平台剪藏需求（从微信、X、公众号等地方收藏），Cubox 比 Obsidian Web Clipper 更强。

访问 https://cubox.pro 注册，装客户端和浏览器扩展。

**关键一步**：配置 Cubox → Obsidian 同步。Cubox 有官方 Obsidian 插件：

在 Obsidian Community plugins 搜 "Cubox" 安装，按提示填 Cubox API key，配置目标目录 `00-Inbox/Cubox/`。

以后 Cubox 里的收藏会自动流进你 vault 的 `00-Inbox/Cubox/`。

---

## 第 5 步：验证全环境

在终端跑：

```bash
# 验证 Claude Code
claude --version

# 验证 vault 路径（替换成你的）
ls "你的vault绝对路径"

# 验证 skill 目录
ls ~/.claude/skills/  # 如果目录不存在: mkdir -p ~/.claude/skills/
```

在 Obsidian 里：

- 新建一个笔记，右键应该有 Templater 相关菜单
- 任何笔记里输入 ```` ```dataview ```` 然后换行写 `LIST`，保存——应该能看到 vault 所有笔记列表

全部通过 → 恭喜，环境就位。

---

## 常见踩坑

### 坑 1：vault 路径含中文或空格

iCloud 的默认路径含空格（`Mobile Documents`），这是没办法避免的（Apple 的锁）。本系统所有 skill 和文档都做了引号保护，但**你自己写 shell 命令时要注意**：

```bash
# ❌ 错
cd /Users/YOUR_NAME/Library/Mobile Documents/...

# ✅ 对
cd "/Users/YOUR_NAME/Library/Mobile Documents/..."
```

### 坑 2：iCloud 同步占位符

iCloud 未下载的文件会显示为 `.icloud` 后缀的小文件。Pipeline 处理前会检测这种情况并报告。如果遇到，手动在 Finder 打开一次目录让 iCloud 下载完就行。

### 坑 3：Claude Code 找不到 skill

装好 skill 后如果对话中触发不了，重启 Claude Code 让它重新扫描 `~/.claude/skills/`。

### 坑 4：Obsidian 里"未命名.md" 泛滥

某些插件（包括 Templater）会在误触时创建空的"未命名.md"。本系统的 Pipeline C 会自动发现并建议你清理。

---

**下一步** → [02 · Vault 结构搭建](02-vault-structure.md)
