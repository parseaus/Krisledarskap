#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
shopt -s nullglob

UT="pdf"
mkdir -p "$UT"

for f in lektioner/*.html; do
  namn=$(basename "$f" .html)
  pdf="$UT/$namn.pdf"

  # hoppa över om PDF:en är nyare än HTML-filen
  if [ -e "$pdf" ] && [ "$pdf" -nt "$f" ] && [ "${1:-}" != "--alla" ]; then
    echo "Hoppar över $namn (oförändrad)"
    continue
  fi

  titel=$(sed -n 's:.*<title>\(.*\)</title>.*:\1:p' "$f" | head -n 1)
  echo "Konverterar $namn ..."
  decktape reveal \
    --size 1280x720 \
    --pdf-title "${titel:-$namn}" \
    --chrome-arg=--allow-file-access-from-files \
    "file://$PWD/$f" "$pdf"
done

echo "Klart. PDF-filerna ligger i $UT/"
