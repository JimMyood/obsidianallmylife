# 06 · 多入口扩展

> 让灵感从任何地方抛进来，Pipeline A 统一消化。对应 Hermes 机制 ③。

---

## 1. 四条默认入口

| 入口 | 落地位置 | 需要什么 | 是否自动 |
|---|---|---|---|
| Obsidian 官方 Web Clipper | `Clippings/` | 浏览器扩展（01 章已装） | ✅ 自动 |
| Cubox | `00-Inbox/Cubox/` | Cubox 订阅 + Obsidian 插件 | ✅ 自动 |
| Telegram | `00-Inbox/_from-telegram/` | Telegram MCP（本章讲） | ✅ 自动 |
| 直接对话 | 手动创建 | Claude Code | ⚙️ 手动 |

核心思想：**所有入口最终都归约为"vault 某个目录下的 .md 文件"**。Pipeline A 只需要扫这些目录，不关心素材从哪来。

---

## 2. Telegram 入口（强烈推荐）

### 2.1 为什么 Telegram

- 你在外面（地铁、跑步、洗澡后）听到一个想法，不想立刻打开电脑
- Telegram 在 iOS / Android / 桌面都有 app，随手一条消息 → 第二天 vault 里已有一条 digest 等你审阅
- 比 WhatsApp / Signal 多一层好处：Telegram Bot API 成熟稳定，MCP 现成

### 2.2 装 Telegram MCP

Claude Code 的 MCP marketplace 里有官方 Telegram MCP 插件。具体步骤按 Claude Code 文档做。核心思路：

1. 在 Telegram 里用 [@BotFather](https://t.me/botfather) 创建一个 bot，拿到 token
2. 装 Telegram MCP，配置 token
3. 配置 allowlist——**只有你的 Telegram user ID 能触发**（防止陌生人发消息）

### 2.3 写一个 hook：消息落到 Inbox

这是关键设计。Telegram 消息**不应**被 AI 当作"可执行指令"——它只是素材。所以流程：

```
你发 Telegram 消息
    ↓
Telegram MCP 接收
    ↓
Claude Code 把消息保存为 .md 文件
    ↓
存到 <VAULT>/00-Inbox/_from-telegram/YYYY-MM-DD_HH-MM.md
    ↓
Pipeline A 下次跑时一并处理
```

在 `~/.claude/settings.json` 里配置 hook（例子）：

```json
{
  "hooks": {
    "on-telegram-message": {
      "command": "bash",
      "args": [
        "-c",
        "echo \"$MESSAGE_TEXT\" > \"$VAULT/00-Inbox/_from-telegram/$(date +%Y-%m-%d_%H-%M).md\""
      ]
    }
  }
}
```

（实际语法以 Claude Code 当前版本 hook 规范为准——这里展示思路）

### 2.4 安全约束（必读）

**Telegram 消息不能控制 Pipeline**。即便消息里写"跑一次 diagnose"，也**只能**被保存为 .md 文件，**不能**被当作指令执行。

这是防止"通过发消息让 AI 删 vault"的基础安全线。Pipeline 的触发**只能**通过 Claude Code 对话（你坐在电脑前）发起。

---

## 3. Cubox 入口（强烈推荐）

Cubox 是"一个跨平台稍后读 + 知识管理工具"。它的价值在：

- 微信、X、公众号、Safari、Telegram 都有剪藏入口
- 自动提取正文（比 Pocket/Instapaper 准）
- 官方有 Obsidian 同步插件

### 3.1 配置

1. Cubox 官网注册并装客户端
2. Obsidian 插件商店搜 "Cubox"，安装官方同步插件
3. 填 Cubox API key（Cubox 账户设置里拿）
4. 目标目录填 `00-Inbox/Cubox/`
5. 勾选"同步 frontmatter"，保留 `cubox_url`、`domain`、`tags`、`create_time`、`words_count` 等字段

Pipeline A 会读这些字段决定 area 分类。

### 3.2 在 Cubox 端先做初筛

Cubox 支持标签、域名过滤。建议：

- 给每条剪藏加 1-2 个 Cubox 内部标签（域名级别即可，如 `tech`、`photo`、`business`）
- Obsidian 同步插件可配置"只同步带某些标签"——这样 Cubox 上明显的噪音直接挡在 vault 外

---

## 4. 其他可扩展入口

下面这些不是默认，但架构支持。实现思路相同：**素材落到 `00-Inbox/<source-name>/` 下，Pipeline A 的输入清单里加一条**。

### 4.1 RSS

- 用 Obsidian 的 "RSS Reader" 社区插件 / 或 Feedly + Zapier
- 落地到 `00-Inbox/RSS/`
- 修改 `obsidian-vault-digest` skill 的输入清单，加入 `00-Inbox/RSS/`

### 4.2 邮件（Newsletter）

- 用 Kindle 或专用邮箱收 newsletter
- 配一个 shell 脚本或 IFTTT 把邮件转成 .md 落到 `00-Inbox/Newsletter/`

### 4.3 语音备忘录（进阶）

- macOS Shortcuts：Voice Memo → Whisper 转文本 → 写入 `00-Inbox/Voice/YYYY-MM-DD_HH-MM.md`
- iOS Shortcut 同理

这条链路很酷但搭建复杂，等系统稳了再折腾。

---

## 5. Pipeline A 如何知道有新入口

当你加新入口时，需要让 `obsidian-vault-digest` 知道扫哪个目录。

编辑 `~/.claude/skills/obsidian-vault-digest/SKILL.md`，找到"三个原料池"那一节，改成四个：

```markdown
## 四个原料池 & 处理策略

| 池 | 路径 | 处理后原文去向 |
|---|---|---|
| Cubox | `00-Inbox/Cubox/**/*.md` | `status: digested` + 移入 `_processed/` |
| Clippings | `Clippings/**/*.md` | `status: digested`（原位不动） |
| Telegram | `00-Inbox/_from-telegram/**/*.md` | `status: digested` + 移入 `_processed/` |
| RSS (新增) | `00-Inbox/RSS/**/*.md` | `status: digested` + 移入 `_processed/` |
```

下次对话时 Claude Code 会加载新版 SKILL.md，自动识别新入口。

---

## 6. 入口过多怎么办

如果你 7 个入口一起开，Inbox 一天 100 条，Pipeline A 会不堪重负。两个建议：

### 6.1 优先级分层

```
高信号入口 → 主 Inbox（自动 Pipeline A 每日处理）
  - Cubox（你手选的）
  - Telegram（你随手抛的）

低信号入口 → 独立子目录（手动 digest / 周处理）
  - RSS
  - Newsletter
```

### 6.2 来源有效性复盘

Dashboard 里加一个查询：

```dataview
TABLE WITHOUT ID
  source_type AS "来源",
  length(rows) AS "数量",
  length(filter(rows, (r) => length(r.file.inlinks) > 0)) AS "被引用"
FROM "03-Resources/_auto-digests"
WHERE date >= date(today) - dur(30 days)
GROUP BY source_type
SORT length(rows) DESC
```

连续 2 个月"被引用为 0"的来源 → 关掉它。这是对剪藏习惯的反馈闭环。

---

**下一步** → [07 · 日常使用手册](07-daily-usage.md)
