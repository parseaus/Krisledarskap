#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

{
  echo '<!DOCTYPE html><html lang="sv"><meta charset="utf-8"><title>Lektioner</title><body><h1>Lektioner</h1><ul>'
  for f in lektioner/*.html; do
    echo "<li><a href=\"$f\">$(basename "$f" .html)</a></li>"
  done
  echo '</ul></body></html>'
} > index.html

git add -A
git commit -m "Uppdatera ${1:-presentationer}" || echo "Inget nytt att spara"
git push
