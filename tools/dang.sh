#!/usr/bin/env bash
# Đăng Release từ hai bộ cài đã kiểm trong ra/. Chỉ workflow Phát hành gọi. APK_SHA: mã của APK do việc ký báo sang. CHI_THU=1: chỉ in ghi chú.
set -euo pipefail; cd "$(dirname "$0")/.."; . tools/phien-ban.sh
dung() { echo "::error::$1"; exit 1; }
E="TrongVeo-$BAN-setup.exe"; A="TrongVeo-$BAN.apk"; M="TrongVeo-$BAN-SHA256.txt"
[ -s "ra/$E" ] || dung "Thiếu bộ cài Windows $E"; [ -s "ra/$A" ] || dung "Thiếu $A"
(cd ra && sha256sum "$E" "$A" > "$M" && cat "$M")
[ -n "${APK_SHA:-}" ] && grep -qxF "$APK_SHA  $A" "ra/$M" || dung "APK không phải tệp vừa được ký."
{ grep '^- ' thay-doi.txt
  printf '\nTải về và cài:\n\n'
  echo "- Windows 10, 11 (64 bit): tải \`$E\`. Bộ cài chưa ký số nên Windows sẽ cảnh báo: bấm Thông tin thêm, rồi Vẫn chạy."
  echo "- Android 8 trở lên: tải \`$A\`, mở tệp và cho phép cài từ nguồn này."
  echo "- Đang dùng bản thử cũ trên Android: gỡ ra rồi cài lại một lần, vì khóa ký đã đổi. Gỡ ứng dụng sẽ mất danh sách phát, yêu thích và thiết lập lưu trong ứng dụng."
  printf '\nVivuzo Play là ứng dụng độc lập, không liên kết với Telegram. Người dùng chịu trách nhiệm về bản quyền của nhạc mình tải.\n\nMã SHA-256:\n\n```\n'; cat "ra/$M"; printf '```\n'; } > ra/ghi-chu.md
cat ra/ghi-chu.md; [ "${CHI_THU:-}" != 1 ] || exit 0
bash tools/kiem-phat-hanh.sh
gh release create "v$BAN" "ra/$E" "ra/$A" "ra/$M" --repo "$GITHUB_REPOSITORY" --target "$GITHUB_SHA" --title "Vivuzo Play $BAN (Bản thử nghiệm)" --notes-file ra/ghi-chu.md --latest
