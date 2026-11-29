#!/usr/bin/env bash
# Turn a resume.html into resume.pdf beside it with headless Chromium, then report the page count.
# Usage: scripts/build-resume.sh applications/<folder>/resume.html
set -euo pipefail
src=$(realpath "$1")
out="${src%.html}.pdf"
chrome=$(command -v chromium || command -v chromium-browser || command -v google-chrome)
"$chrome" --headless=new --disable-gpu --no-sandbox --no-pdf-header-footer \
  --print-to-pdf="$out" "file://$src" 2>/dev/null
echo "pages: $(pdfinfo "$out" | awk '/^Pages/{print $2}')  ->  $out"
