# 08 · 常见问题与排障

> 按"症状"组织，你出问题时直接按 Ctrl+F 搜关键词。

---

## Pipeline 相关

### Q：对话里说"跑一次 diagnose"没反应 / 没触发 skill

**排查**：

1. 确认 skill 装对了位置：
   ```bash
   ls ~/.claude/skills/obsidian-vault-diagnose/SKILL.md
   ```
2. 确认 SKILL.md 的 frontmatter 完整：
   ```bash
   head -5 ~/.claude/skills/obsidian-vault-diagnose/SKILL.md
   ```
   应该看到 `name:` 和 `description:` 字段。
3. 重启 Claude Code。
4. 试更明确的触发词："调用 obsidian-vault-diagnose skill"

### Q：Pipeline A 产出的 digest 里 wikilink 是假的（指向不存在的笔记）

**原因**：防套话阀门没生效。
**解法**：
1. 检查 `obsidian-vault-digest/SKILL.md` 里是否还有"防套话阀门（关键）"这一节，以及"强制 grep vault"的指示
2. 重新强调：给 AI 发消息 "接下来所有 digest 操作前必须先 grep vault 验证 wikilink 存在，否则降级为纯收藏"
3. 如果持续出假链接 → 降级 prompt，减少 area 清单，让 AI 难度降低

### Q：AI 把明显有价值的素材标成"噪音"

**原因**：area 清单里缺对应领域。
**解法**：检查 `tpl-auto-digest.md` 的 `area` 字段注释，加上这个领域。

### Q：AI 把明显是噪音的素材标成"值得处理"

**原因**：你的 Cubox/Web Clipper 端没做初筛，什么都收。
**解法**：
1. Cubox 端加严筛选（按域名白名单 / 标签过滤）
2. 给 AI 写 feedback memory：`feedback_digest_filtering.md`，写上"营销稿/空洞观点一律判为噪音"

---

## Vault 结构相关

### Q：Dataview 查询不显示数据

**排查**：

1. 路径是否带 `"`：`FROM "03-Resources"` 对，`FROM 03-Resources` 错
2. 路径大小写是否一致（macOS 默认不区分但 Linux 区分）
3. 字段名是否对齐。比如查询写 `WHERE type = "wiki"`，但你笔记 frontmatter 写的是 `Type: wiki`（大写） → 不匹配
4. 打开 Obsidian 的 Developer Console（Ctrl+Shift+I），看 Dataview 有没有报错

### Q：新笔记不自动套模板

**原因**：Templater 配置问题。
**排查**：
1. Settings → Templater → **Trigger Templater on new file creation** 是否勾选
2. Template folder location 是否正确（应填 `50-Templates`，不要带 `/`）
3. 模板文件本身是否有 Templater 语法错误（比如 `<% tp.date.now(...) %>` 少了括号）

### Q：Knowledge Dashboard 打开很卡

**原因**：Dataview 查询太多或范围太大（比如 `FROM "04-Archive"` 扫 693 篇）。
**解法**：
1. 给每个查询加 `LIMIT`（10 / 15 / 25）
2. 高频查询用 `WHERE date >= date(today) - dur(...)` 限时间范围
3. 拆 Dashboard 成多个子 MOC 分层

---

## Memory 相关

### Q：新对话 AI 不记得我的 vault 结构

**原因**：`MEMORY.md` 没加载，或 `project_vault_structure.md` 没写。
**排查**：
1. `ls ~/.claude/projects/` 找到你项目对应的 hash 目录
2. 确认 `memory/MEMORY.md` 存在且指向了 `project_vault_structure.md`
3. Claude Code 启动目录是否对——每次启动位置决定了加载哪个项目的 memory

### Q：MEMORY.md 越写越长，快 200 行了

**解法**：
1. 把 `MEMORY.md` 当**纯索引**，每条一行。长内容一定放进子文件
2. 每月跑一次 consolidate
3. 过期记忆直接删（比如描述了一个已结束的项目）

---

## iCloud / 同步相关

### Q：vault 里有 `.icloud` 后缀的小文件，Pipeline 读不到内容

**原因**：iCloud 没下载完整文件。
**解法**：
1. 在 Finder 打开 vault 根目录
2. 右键 → "Download Now" / "立即下载"
3. 或者打开 Obsidian 让它自动触发下载

### Q：两台 Mac 之间 Pipeline 产出冲突

**原因**：A 机器在处理同一条 Cubox 时，B 机器 iCloud 还没同步到"已 digested"状态。
**解法**：
1. 只在**一台**机器跑 Pipeline，另一台只做阅读/手写
2. 或者两台机器时间错开至少 10 分钟
3. 真冲突时 Obsidian 会生成 `conflict-` 前缀文件，手动合并

### Q：中文路径/文件名让 shell 命令报错

**症状**：`no such file or directory` + 乱码
**原因**：shell 变量展开时没加引号，中文 + 空格 + 特殊字符组合爆炸。
**解法**：
```bash
# ❌
for f in $(find 02-Areas -name "*.md"); do echo $f; done

# ✅ 用 null-delimited
find 02-Areas -name "*.md" -print0 | while IFS= read -r -d '' f; do
  echo "$f"
done
```

---

## 性能相关

### Q：Pipeline C 跑一次要 5 分钟以上

**原因**：vault 太大（> 5000 篇）或 grep `04-Archive` 扫太深。
**解法**：
1. 在 `obsidian-vault-diagnose/SKILL.md` 里把 Archive 扫描关掉，或限定 `-mtime -30`
2. 孤岛扫描限定只扫 `02-Areas` + `07-Knowledge`，不扫 Resources（那里 digest 本就没入链）
3. 把诊断周期从"过去 7 天"改"过去 3 天"

### Q：API token 消耗过大

**原因**：单次 digest 塞进去太多原文。
**解法**：
1. 限制 Pipeline A 每次最多处理 5-10 条
2. 原文超过 3000 字时只读前 1500 字 + 末尾 500 字
3. 用 Haiku 模型跑分诊，只在🌱档才用 Sonnet/Opus 做 digest

---

## 信任相关（最重要）

### Q：我不敢让 AI 写我的 vault，哪怕有可逆痕迹

**这个担心是合理的**。建议：

1. 先只开 Pipeline C（只读不写），跑 2-4 周建立信任
2. 然后 Pipeline A 只处理 3 条/次，手动检查后再推
3. 设一个"净化日"：每月 15 号，批量删掉所有 30 天前未被引用的 digest
   ```bash
   find "$VAULT/03-Resources/_auto-digests" -name "*.md" -mtime +30 -exec grep -L "inlinks" {} \;
   ```
4. 真受不了 → 关掉 Pipeline A，只留 Pipeline C。那也是个健康的系统。

### Q：我发现 AI 把我之前写的笔记改了！

**这违反了硬约束**，不应该发生。
**紧急处理**：
1. 立即关闭所有 Pipeline：`mv ~/.claude/skills/obsidian-vault-digest ~/.claude/skills/obsidian-vault-digest.disabled`
2. `git log` 或 iCloud 版本历史找回原版笔记
3. 检查 SKILL.md 里是否不小心写了修改用户笔记的指令
4. 重写硬约束，显式列出"禁止修改路径"清单

可逆痕迹 + 分区隔离设计就是为了让这种事不发生——如果发生了，一定是 skill prompt 写漏了，修好再开。

---

## 还没解决？

1. 在本仓库开一个 Issue：https://github.com/YOUR_USERNAME/obsidianallmylife/issues
2. 带上：
   - 症状（做了什么 → 期望什么 → 实际什么）
   - SKILL.md 相关片段
   - Claude Code 版本
   - 操作系统
3. 敏感信息（vault 路径、个人 memory）请脱敏

---

**回到 [README](../README.md)** | **文档索引** [00](00-philosophy-and-design.md) · [01](01-environment-setup.md) · [02](02-vault-structure.md) · [03](03-templates.md) · [04](04-pipelines.md) · [05](05-memory.md) · [06](06-multi-entry.md) · [07](07-daily-usage.md) · 08
