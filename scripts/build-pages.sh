#!/usr/bin/env bash
set -euo pipefail

gleam run -m lustre/dev build
rm -f dist/style.css
sed 's|src="/grabovoi.js"|src="./grabovoi.js"|' dist/index.html > dist/index.tmp.html
mv dist/index.tmp.html dist/index.html
cp dist/index.html dist/404.html
