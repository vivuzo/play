#!/usr/bin/env bash
# Dựng APK chính thức, CHƯA KÝ, vào ra/tho.apk. Việc này chạy mã của bên thứ ba nên không được chạm vào khóa ký.
set -euo pipefail; cd "$(dirname "$0")/.."; . tools/phien-ban.sh; mkdir -p ra
npm ci --no-audit --no-fund; node tools/dung-android.mjs
[ -n "$(ls android/app/src/main/jniLibs/arm64-v8a/lib7z.so android/app/src/main/jniLibs/arm64-v8a/libffmpeg.so 2>/dev/null | sed -n 2p)" ] || { bash tools/dung-7z.sh; bash tools/dung-ffmpeg.sh; }
export BUILD=$MA; cd android
for i in 1 2 3; do gradle --no-daemon --console=plain :app:assembleRelease && break; [ "$i" = 3 ] && { echo "::error::Dựng APK hỏng sau 3 lần"; exit 1; }; sleep $((i * 60)); done
cp app/build/outputs/apk/release/app-release-unsigned.apk ../ra/tho.apk; ls -la ../ra
