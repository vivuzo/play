#!/usr/bin/env bash
# Ký ra/tho.apk thành ra/TrongVeo-<phiên bản>.apk. Sai khóa, thiếu khóa hoặc thiếu chung-thu.txt thì dừng.
# KS_B64, KS_PASS: khóa ký. CHI_THU=1: chỉ dùng với khóa tạm trong bài thử, không đối chiếu vân tay.
set -euo pipefail; cd "$(dirname "$0")/.."; . tools/phien-ban.sh
dung() { echo "::error::$1"; exit 1; }
[ -n "${KS_B64:-}" ] || dung "Chưa nạp TV_KEYSTORE_B64 vào môi trường phat-hanh."
[ -n "${KS_PASS:-}" ] || dung "Chưa nạp TV_KEYSTORE_PASS vào môi trường phat-hanh."
umask 077; TAM=$(mktemp -d); trap 'rm -rf "$TAM"' EXIT; K="$TAM/tv.jks"; A="ra/TrongVeo-$BAN.apk"; rm -f "$A"
KS_PASS=$(printf %s "$KS_PASS" | tr -d '\r\n'); export KS_PASS
printf %s "$KS_B64" | tr -d '[:space:]' | base64 -d > "$K" 2>/dev/null || dung "TV_KEYSTORE_B64 không đúng dạng. Chép lại toàn bộ nội dung tệp TV_KEYSTORE_B64.txt."
unset KS_B64
keytool -exportcert -keystore "$K" -storepass:env KS_PASS -alias trongveo -file "$TAM/cc" >/dev/null 2>&1 || dung "Không mở được khóa. Kiểm lại TV_KEYSTORE_B64 và TV_KEYSTORE_PASS."
VT=$(sha256sum "$TAM/cc" | cut -d' ' -f1)
if [ "${CHI_THU:-}" = 1 ]; then DUNG=$VT; else DUNG=$(bash tools/van-tay.sh); fi
[ "$VT" = "$DUNG" ] || dung "Sai khóa ký: khóa đã nạp có vân tay $VT, chung-thu.txt ghi $DUNG. Không ký."
BT=$(ls -d "$ANDROID_HOME"/build-tools/* | sort -V | tail -1)
"$BT/zipalign" -f -P 16 4 ra/tho.apk "$TAM/can.apk"
"$BT/apksigner" sign --ks "$K" --ks-pass env:KS_PASS --ks-key-alias trongveo --out "$TAM/ky.apk" "$TAM/can.apk"
CC=$("$BT/apksigner" verify --print-certs "$TAM/ky.apk" | grep 'certificate SHA-256 digest' | awk '{print $NF}' | sort -u)
[ "$CC" = "$DUNG" ] || dung "Chữ ký trên APK không khớp: $CC"
TT=$("$BT/aapt" dump badging "$TAM/ky.apk")
grep -q "^package: name='vn.trongveo.app' versionCode='$MA' versionName='$BAN'" <<<"$TT" || dung "APK sai mã ứng dụng hoặc phiên bản: $(sed -n 1p <<<"$TT")"
if grep -q '^application-debuggable' <<<"$TT"; then dung "APK còn bật gỡ lỗi."; fi
mkdir -p ra; install -m 644 "$TAM/ky.apk" "$A"; SHA=$(sha256sum "$A" | cut -d' ' -f1)
echo "ĐẠT  $A, versionCode $MA, vân tay $VT, SHA-256 $SHA"
if [ -n "${GITHUB_OUTPUT:-}" ]; then echo "sha=$SHA" >> "$GITHUB_OUTPUT"; fi
