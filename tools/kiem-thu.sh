#!/bin/bash
# Kiểm thử nhanh trên Linux, không tốn phút GitHub. Thoát mã 0 là đạt. Cần: apt-get install 7zip 7zip-rar libchromaprint-tools ffmpeg, Google Chrome.
set -uo pipefail; cd "$(dirname "$0")/.."
HONG=0; N=$(mktemp -d)
bai() { local t=$1; shift; if "$@" >"$N/$t" 2>&1; then echo "ĐẠT   $t"; else echo "HỎNG  $t"; tail -20 "$N/$t"; HONG=1; fi; }
can() { for c in "$@"; do command -v "$c" >/dev/null || { echo "Máy này thiếu $c"; exit 1; }; done; }
can node ffmpeg 7z google-chrome
[ -d node_modules ] || npm ci --no-audit --no-fund --ignore-scripts >/dev/null || exit 1
mkdir -p bin/linux; for c in ffmpeg ffprobe 7z fpcalc; do [ -e bin/linux/$c ] || { command -v $c >/dev/null && ln -s "$(command -v $c)" bin/linux/$c; }; done
bai loi npm test
bai goi-android node tools/dung-android.mjs
bai giao-dien-dien-thoai node test/android-ui.test.js
exit $HONG
