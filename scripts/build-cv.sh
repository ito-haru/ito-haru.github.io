#!/usr/bin/env bash
# data/*.yml から CV（日本語・英語の PDF）を cv/ に生成する。
# 出力: cv/cv-ja.pdf, cv/cv-en.pdf（_quarto.yml の resources でサイトにコピーされる）
set -euo pipefail
cd "$(dirname "$0")/.."

QUARTO=quarto
command -v quarto >/dev/null 2>&1 || QUARTO=/Applications/quarto/bin/quarto

# 和文フォント（Mac はヒラギノ明朝，それ以外は Noto Serif CJK JP）
if [ "$(uname)" = "Darwin" ]; then CJK="Hiragino Mincho ProN"; else CJK="Noto Serif CJK JP"; fi

for lang in ja en; do
  "$QUARTO" typst compile cv/cv.typ "cv/cv-$lang.pdf" --root . --input "lang=$lang" --input "cjk=$CJK"
done
