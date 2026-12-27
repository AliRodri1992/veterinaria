#!/bin/sh
# Exercise the real Sass/PostCSS pipeline without editing the running app.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
cleanup() {
  if [ -n "${watcher:-}" ]; then
    kill "$watcher" 2>/dev/null || true
    wait "$watcher" 2>/dev/null || true
  fi
  rm -rf "$work"
}
trap cleanup EXIT
cd "$work"
ln -s "$root/node_modules" node_modules
cp "$root/package.json" .
mkdir -p app/assets/stylesheets app/assets/builds
source_file=app/assets/stylesheets/_palette.scss
output=app/assets/builds/application.css
echo '@use "palette";' > app/assets/stylesheets/application.bootstrap.scss
echo 'body { color: red; }' > "$source_file"
echo 'stale' > "$output"

await_text() {
  for attempt in $(seq 1 150); do
    if grep -q "$1" "$2" 2>/dev/null; then return; fi
    sleep 0.1
  done
  cat watcher.log >&2
  echo "Missing $1 in $2" >&2
  exit 1
}

node "$root/script/watch-css.mjs" > watcher.log 2>&1 &
watcher=$!
await_text 'color: red' tmp/application.css
# Save again between Sass and PostCSS.
echo 'body { color: green; }' > "$source_file"
await_text 'color: green' "$output"
await_text ready tmp/css-ready
echo 'body {' > "$source_file"
await_text 'Build failed' watcher.log
grep -q 'color: green' "$output"
echo 'body { color: blue; }' > palette.tmp
mv palette.tmp "$source_file"
await_text 'color: blue' "$output"
rm "$output"
await_text 'color: blue' "$output"
echo 'CSS watcher passed startup, queued saves, error recovery and output regeneration.'
