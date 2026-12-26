#!/usr/bin/env bash
# Builds every folder in demos/ into static/play/<name>/ so Zola serves it at /play/<name>/.
#   - Folder with a Cargo.toml  -> Rust demo, compiled to WebAssembly
#   - Any other folder          -> copied as-is (plain HTML/JS demos)
#
# Needs (for Rust demos): rustup target add wasm32-unknown-unknown
set -euo pipefail
shopt -s nullglob
cd "$(dirname "$0")"

OUT="static/play"
CACHE="demos/.cache"
MQ_JS_URL="https://not-fl3.github.io/miniquad-samples/mq_js_bundle.js"

rm -rf "$OUT"
mkdir -p "$OUT"

for dir in demos/*/; do
  name="$(basename "$dir")"
  case "$name" in target|.cache) continue ;; esac
  dest="$OUT/$name"
  mkdir -p "$dest"

  if [ -f "$dir/Cargo.toml" ]; then
    echo "==> Rust demo: $name"
    (cd demos && cargo build --release --target wasm32-unknown-unknown -p "$name")
    wasm_name="${name//-/_}"   # cargo turns hyphens into underscores
    cp "demos/target/wasm32-unknown-unknown/release/${wasm_name}.wasm" "$dest/demo.wasm"
    cp "$dir/index.html" "$dest/"
    if [ ! -f "$CACHE/mq_js_bundle.js" ]; then
      mkdir -p "$CACHE"
      curl -sfL "$MQ_JS_URL" -o "$CACHE/mq_js_bundle.js"
    fi
    cp "$CACHE/mq_js_bundle.js" "$dest/"
  else
    echo "==> Static demo: $name"
    cp -r "$dir". "$dest/"
  fi
done

echo "Demos built into $OUT/"
