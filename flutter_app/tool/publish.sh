#!/bin/sh
# Builds the card into ../public/ayie-iza, which the Next.js site serves at
# /ayie-iza. Commit and push the result to put it online.
set -e
cd "$(dirname "$0")/.."
site=../public/ayie-iza

rm -rf .dart_tool/flutter_build build/web
# The variable stops Git Bash from turning /ayie-iza/ into a Windows path.
MSYS_NO_PATHCONV=1 flutter build web --release --no-web-resources-cdn --base-href /ayie-iza/

# Never publish an incomplete build.
for file in index.html main.dart.js manifest.json images/thumbnail.jpg assets/AssetManifest.bin.json; do
  test -s "build/web/$file" || { echo "Missing: $file"; exit 1; }
done

rm -rf "$site"
mkdir -p "$site"
cp -r build/web/. "$site"
# Debug symbols and settings that are not needed there.
find "$site" -name '*.symbols' -delete
rm -f "$site/vercel.json" "$site/.last_build_id"
