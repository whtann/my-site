#!/usr/bin/env bash
# Creates an empty demo for you to fill in.
#
#   ./new-demo.sh rust my-sim     Rust demo (macroquad, compiled to WebAssembly)
#   ./new-demo.sh js my-thing     plain HTML/JavaScript demo
#
# It creates:
#   demos/<name>/              the demo's code
#   content/demos/<name>.md    its page on the site (/demos/<name>/)
set -euo pipefail
cd "$(dirname "$0")"

kind="${1:-}"; name="${2:-}"
if [[ -z "$kind" || -z "$name" ]]; then
  echo "Usage: $0 rust|js <name>   (name: lowercase letters, digits, hyphens)" >&2
  exit 1
fi
if [[ ! "$name" =~ ^[a-z][a-z0-9-]*$ ]]; then
  echo "Name must start with a letter and use only lowercase letters, digits, hyphens." >&2
  exit 1
fi
if [[ -e "demos/$name" ]]; then
  echo "demos/$name already exists." >&2
  exit 1
fi

today="$(date +%Y-%m-%d)"
mkdir -p "demos/$name"

case "$kind" in
  rust)
    mkdir -p "demos/$name/src"
    cat > "demos/$name/Cargo.toml" <<EOF
[package]
name = "$name"
version = "0.1.0"
edition = "2021"

[dependencies]
macroquad = "0.4"
EOF
    cat > "demos/$name/src/main.rs" <<EOF
use macroquad::prelude::*;

#[macroquad::main("$name")]
async fn main() {
    loop {
        clear_background(BLACK);
        // Your code here.
        next_frame().await
    }
}
EOF
    cat > "demos/$name/index.html" <<EOF
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>$name</title>
  <style>
    html, body, canvas { margin: 0; padding: 0; width: 100%; height: 100%;
      overflow: hidden; position: absolute; background: black; z-index: 0; }
  </style>
</head>
<body>
  <canvas id="glcanvas" tabindex="1"></canvas>
  <script src="mq_js_bundle.js"></script>
  <script>load("demo.wasm");</script>
</body>
</html>
EOF
    # Register in the Cargo workspace
    perl -0pi -e 's/members = \[/members = [\n    "'"$name"'",/' demos/Cargo.toml
    lang="Rust / WASM"
    ;;
  js)
    cat > "demos/$name/index.html" <<EOF
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>$name</title>
  <style>
    html, body { margin: 0; height: 100%; overflow: hidden; background: black; }
    canvas { display: block; width: 100%; height: 100%; }
  </style>
</head>
<body>
  <canvas id="c"></canvas>
  <script src="main.js"></script>
</body>
</html>
EOF
    cat > "demos/$name/main.js" <<'EOF'
const canvas = document.getElementById("c");
const ctx = canvas.getContext("2d");

// Your code here.
EOF
    lang="JavaScript"
    ;;
  *)
    rmdir "demos/$name"
    echo "Kind must be 'rust' or 'js'." >&2
    exit 1
    ;;
esac

cat > "content/demos/$name.md" <<EOF
+++
title = "$name"
date = $today
description = ""
template = "demo.html"
[extra]
demo = "$name"
lang = "$lang"
source = ""
+++
EOF

echo "Created demos/$name/ and content/demos/$name.md"
echo "Embed it in a post (optional):  {{ demo(name=\"$name\") }}"
