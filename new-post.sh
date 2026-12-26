#!/usr/bin/env bash
# Usage: ./new-post.sh "My post title" [tag1 tag2 ...]
# Creates content/blog/YYYY-MM-DD-my-post-title.md and opens it in $EDITOR.
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "Usage: $0 \"Post title\" [tags...]" >&2
  exit 1
fi

title="$1"; shift
today="$(date +%Y-%m-%d)"
slug="$(echo "$title" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+|-+$//g')"
file="content/blog/${today}-${slug}.md"

if [ -e "$file" ]; then
  echo "Already exists: $file" >&2
  exit 1
fi

tags=""
for t in "$@"; do tags="${tags}\"${t}\", "; done
tags="${tags%, }"

# Escape double quotes in the title for TOML.
safe_title="${title//\"/\\\"}"

cat > "$file" <<EOF
+++
title = "${safe_title}"
date = ${today}
[taxonomies]
tags = [${tags}]
+++

EOF

echo "Created $file"
"${EDITOR:-nano}" "$file"
