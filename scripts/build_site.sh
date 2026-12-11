#!/usr/bin/env bash
# Build every demo for JS (release) and assemble the static site in _site/.
set -euo pipefail
cd "$(dirname "$0")/.."
moon build --target js --release
out=_site
rm -rf "$out"
mkdir -p "$out/js"
cp site/*.html site/*.css "$out/"
for demo in svg_demo bezier clock todo springs charts_gallery; do
  cp "_build/js/release/build/bobzhang/examples/$demo/$demo.js" "$out/js/$demo.js"
done
touch "$out/.nojekyll"
echo "site assembled in $out/"
