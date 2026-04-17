#!/bin/bash
# 把 MANUAL.md 转成图文并茂的 PDF
# 1. 抽出 mermaid 块 → 用 mmdc 渲染成 PNG
# 2. 替换 mermaid 块为 PNG 引用，生成 MANUAL-pdf.md
# 3. 用 md-to-pdf 生成 MANUAL.pdf
set -e

cd "$(dirname "$0")/.."

# === 依赖检查 ===
missing=""
for dep in node npm python3; do
  command -v "$dep" >/dev/null 2>&1 || missing="$missing $dep"
done
if [ -n "$missing" ]; then
  echo "❌ 缺少依赖:$missing"
  echo "   macOS: brew install node python3"
  echo "   Linux: apt install nodejs npm python3"
  exit 1
fi
# pandoc 仅 DOCX 需要，PDF 不依赖
if ! command -v pandoc >/dev/null 2>&1; then
  echo "⚠️  pandoc 未装，将跳过 DOCX 生成。装：brew install pandoc"
fi

mkdir -p assets build

echo "=== Step 1: 抽出 mermaid 块并渲染 ==="

python3 <<'PY'
import re, pathlib
src = pathlib.Path("MANUAL.md").read_text()
blocks = re.findall(r"```mermaid\n(.*?)\n```", src, flags=re.DOTALL)
for i, blk in enumerate(blocks, 1):
    pathlib.Path(f"assets/diagram-{i}.mmd").write_text(blk + "\n")
    print(f"wrote assets/diagram-{i}.mmd ({len(blk)} chars)")
PY

# 渲染每个 mmd -> png（高分辨率）
for f in assets/diagram-*.mmd; do
  base=$(basename "$f" .mmd)
  echo "rendering $base..."
  npx --yes -p @mermaid-js/mermaid-cli mmdc \
    -i "$f" \
    -o "assets/$base.png" \
    -w 1400 \
    -b transparent \
    --quiet 2>&1 | tail -3
done

ls -la assets/*.png

echo ""
echo "=== Step 2: 构建 MANUAL-pdf.md（用图片替换 mermaid 块）==="

python3 <<'PY'
import re, pathlib
src = pathlib.Path("MANUAL.md").read_text()
counter = {"n": 0}
def replace(m):
    counter["n"] += 1
    return f"![架构图](assets/diagram-{counter['n']}.png)"
out = re.sub(r"```mermaid\n.*?\n```", replace, src, flags=re.DOTALL)
pathlib.Path("build/MANUAL-pdf.md").write_text(out)
print(f"replaced {counter['n']} mermaid blocks")
print(f"wrote build/MANUAL-pdf.md ({len(out)} chars)")
PY

echo ""
echo "=== Step 3: 生成 PDF ==="

npx --yes md-to-pdf build/MANUAL-pdf.md \
  --basedir . \
  --stylesheet scripts/pdf-style.css \
  --pdf-options '{"format":"A4","margin":{"top":"25mm","right":"20mm","bottom":"25mm","left":"20mm"},"printBackground":true,"displayHeaderFooter":true,"headerTemplate":"<div style=\"font-size:9px;color:#888;margin-left:20mm\">obsidianallmylife · 完整系统说明书</div>","footerTemplate":"<div style=\"font-size:9px;color:#888;width:100%;text-align:center\"><span class=\"pageNumber\"></span> / <span class=\"totalPages\"></span></div>"}' \
  --document-title "obsidianallmylife · 完整系统说明书" \
  --launch-options '{"args":["--no-sandbox","--disable-setuid-sandbox"]}' 2>&1 | tail -10

# md-to-pdf 默认输出到源文件旁，挪到根目录
if [ -f "build/MANUAL-pdf.pdf" ]; then
  mv build/MANUAL-pdf.pdf MANUAL.pdf
  echo ""
  echo "✅ PDF 已生成: $(pwd)/MANUAL.pdf"
  echo "   大小: $(du -h MANUAL.pdf | cut -f1)"
  echo "   页数（估）: $(du -b MANUAL.pdf 2>/dev/null | awk '{print int($1/40000)}' || echo '~40')"
else
  echo "❌ PDF 生成失败，检查错误"
  exit 1
fi

echo ""
echo "=== Step 4: 生成 DOCX（可编辑版）==="
if which pandoc >/dev/null 2>&1; then
  pandoc build/MANUAL-pdf.md \
    -f markdown+auto_identifiers+header_attributes+backtick_code_blocks+pipe_tables \
    -t docx \
    --resource-path=".:assets" \
    --toc --toc-depth=2 \
    --metadata title="obsidianallmylife · 完整系统说明书" \
    --metadata author="obsidianallmylife" \
    -o MANUAL.docx 2>&1 | grep -v "WARNING\|translations" || true
  echo "✅ DOCX: $(pwd)/MANUAL.docx  ($(du -h MANUAL.docx | cut -f1))"
else
  echo "⚠️  pandoc 未装，跳过 DOCX 生成。装：brew install pandoc"
fi
