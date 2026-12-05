#!/bin/sh
# Demo script: build the CLI to wasm and native, then run the demo
# through both `moon run` (wasm via moonrun) and the native binary.
# Usage: sh demo/run-demo.sh   (run from the repository root)
set -e
cd "$(dirname "$0")/.."
export PATH="$HOME/.moon/bin:$PATH"

echo "== moon run cmd/main -- demo (wasm) =="
moon run cmd/main -- demo

echo ""
echo "== wasm file via moonrun =="
moon build
moonrun _build/wasm/debug/build/cmd/main/main.wasm check idcard 11010519491231002X

echo ""
echo "== native binary =="
moon build --target native
./_build/native/debug/build/cmd/main/main.exe check mobile 13800138000
