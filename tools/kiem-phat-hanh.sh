#!/usr/bin/env bash
# Kiểm mọi điều kiện trước khi phát hành. Thiếu một điều kiện là dừng. Cần GH_TOKEN, GITHUB_REPOSITORY, GITHUB_REF, GITHUB_EVENT_NAME.
set -euo pipefail; cd "$(dirname "$0")/.."; . tools/phien-ban.sh
dung() { echo "::error::$1"; exit 1; }
[ "${GITHUB_EVENT_NAME:-}" = workflow_dispatch ] && [ "${GITHUB_REF:-}" = refs/heads/main ] || dung "Chỉ phát hành khi bấm Run workflow trên nhánh main."
[ -f chung-thu.txt ] || dung "Chưa có chung-thu.txt. Chạy TAO-KHOA-KY.bat trên máy chủ dự án, rồi thêm tệp này vào gốc kho, nội dung là vân tay khóa."
bash tools/van-tay.sh >/dev/null
[ "$(sed -n 1p thay-doi.txt)" = "# $BAN" ] || dung "Dòng đầu thay-doi.txt phải là \"# $BAN\". Hãy ghi thay đổi của bản này."
sed -n 2p thay-doi.txt | grep -q '^- Bản thử nghiệm' || dung "Dòng thứ hai của thay-doi.txt phải bắt đầu bằng \"- Bản thử nghiệm\"."
CU=$(gh api "repos/$GITHUB_REPOSITORY/releases?per_page=100" --jq '.[].tag_name')
THE=$(gh api "repos/$GITHUB_REPOSITORY/git/matching-refs/tags/v$BAN" --jq '.[].ref')
if grep -qxF "v$BAN" <<<"$CU" || grep -qxF "refs/tags/v$BAN" <<<"$THE"; then dung "Phiên bản $BAN đã có Release hoặc tag. Tăng số phiên bản trong package.json rồi làm lại."; fi
LON=$( { grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' <<<"$CU" || true; echo "v$BAN"; } | sort -V | tail -1)
[ "$LON" = "v$BAN" ] || dung "Phiên bản $BAN thấp hơn bản đã phát hành ($LON)."
echo "ĐẠT  đủ điều kiện phát hành $BAN (versionCode $MA)"
