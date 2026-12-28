#!/usr/bin/env bash
# Thử đường ký bằng khóa tạm: đúng khóa thì ký được; thiếu khóa, thiếu chung-thu.txt, sai khóa, sai mật khẩu đều phải dừng và không để lại APK. Cần ra/tho.apk
set -uo pipefail; cd "$(dirname "$0")/.."; . tools/phien-ban.sh; unset GITHUB_OUTPUT; W=$(mktemp -d); HONG=0; A="ra/TrongVeo-$BAN.apk"; CT=; [ -f chung-thu.txt ] && { cp chung-thu.txt "$W/ct"; CT=1; }
don() { rm -f chung-thu.txt; [ -n "$CT" ] && cp "$W/ct" chung-thu.txt; rm -rf "$W"; }; trap don EXIT
tao() { keytool -genkeypair -keystore "$W/$1" -storetype PKCS12 -alias trongveo -keyalg RSA -keysize 2048 -validity 1 -storepass matkhau-tam -dname "CN=Thu" 2>/dev/null; base64 -w0 "$W/$1"; }
K1=$(tao a.jks); K2=$(tao b.jks); van() { keytool -exportcert -keystore "$W/$1" -storepass matkhau-tam -alias trongveo 2>/dev/null | sha256sum | cut -d' ' -f1; }
phai_dung() { local t=$1 r; shift; r=$(env "$@" bash tools/ky.sh 2>&1); if [ $? != 0 ] && [ ! -e "$A" ] && grep -q '::error::' <<<"$r"; then echo "ĐẠT   dừng khi $t: $(grep -m1 -o '::error::.*' <<<"$r" | cut -c10-110)"; else echo "HỎNG  không dừng khi $t: $r"; HONG=1; fi; }
rm -f chung-thu.txt; phai_dung "chưa có chung-thu.txt" KS_B64="$K1" KS_PASS=matkhau-tam
van b.jks > chung-thu.txt; phai_dung "sai khóa" KS_B64="$K1" KS_PASS=matkhau-tam
van a.jks > chung-thu.txt; phai_dung "chưa nạp khóa" KS_B64= KS_PASS=matkhau-tam; phai_dung "chưa nạp mật khẩu" KS_B64="$K1" KS_PASS=; phai_dung "sai mật khẩu" KS_B64="$K1" KS_PASS=sai; phai_dung "khóa hỏng" KS_B64=abc KS_PASS=matkhau-tam
: > chung-thu.txt; phai_dung "chung-thu.txt trống" KS_B64="$K1" KS_PASS=matkhau-tam
van a.jks | sed 's/../&:/g; s/:$//' | tr a-f A-F > chung-thu.txt; KS_B64="$K1" KS_PASS=matkhau-tam bash tools/ky.sh && [ -s "$A" ] || { echo "HỎNG  không ký được bằng khóa đúng"; HONG=1; }
exit $HONG
