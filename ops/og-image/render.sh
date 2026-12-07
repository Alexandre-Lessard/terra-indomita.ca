#!/usr/bin/env bash
# Render og-image.html to the site's share image (1200 × 630 JPEG).
# Needs google-chrome and ImageMagick (convert).
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
out="$here/../../frontend/public/images/og-terra-indomita.jpg"
png="$(mktemp --suffix=.png)"
trap 'rm -f "$png"' EXIT
google-chrome --headless=new --disable-gpu --hide-scrollbars \
  --allow-file-access-from-files --window-size=1200,630 \
  --screenshot="$png" "file://$here/og-image.html" 2>/dev/null
convert "$png" -strip -quality 85 "$out"
echo "Wrote $out"
