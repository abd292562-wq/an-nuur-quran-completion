#!/usr/bin/env bash
# 114-ka suuradood ee Al-Xusari soo deji oo hubi:  tool/fetch_audio.sh GALKA
set -euo pipefail
sums="$(cd "$(dirname "$0")" && pwd)/source.sha256"
mkdir -p "$1" && cd "$1"
seq -f '%03g' 114 | xargs -P 6 -I{} sh -c \
  'test -s {}.mp3 || { curl -fsSL --retry 5 --retry-all-errors -o {}.part https://server13.mp3quran.net/husr/{}.mp3 && mv {}.part {}.mp3; }'
sha256sum --quiet -c "$sums" && echo "114 suuradood waa sax"
