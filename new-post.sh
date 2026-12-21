#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

if [ $# -lt 1 ]; then
  cat >&2 <<'USAGE'
Usage:
  ./new-post.sh "タイトル" [slug]

[slug] overrides the date-based slug (must not already exist).
USAGE
  exit 1
fi

title="$1"
custom_slug="${2:-}"
date_str="$(date +%Y-%m-%d)"

if [ -n "$custom_slug" ]; then
  dir="posts/$custom_slug"
  if [ -e "$dir" ]; then
    echo "Error: $dir already exists" >&2
    exit 1
  fi
else
  dir="posts/$date_str"
  n=2
  while [ -e "$dir" ]; do
    dir="posts/$date_str-$n"
    n=$((n + 1))
  done
fi
mkdir -p "$dir"

cat > "$dir/index.qmd" <<EOF
---
title: "$title"
author: "Haruto Ito"
date: "$date_str"
lang: ja
---

EOF

echo "Created $dir/index.qmd"
