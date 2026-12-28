#!/usr/bin/env bash
# In vân tay SHA-256 của khóa ký chính thức ghi trong chung-thu.txt: 64 ký tự, chữ thường. Nhận cả dạng có dấu hai chấm.
set -euo pipefail; cd "$(dirname "$0")/.."
[ -f chung-thu.txt ] || { echo "::error::Chưa có chung-thu.txt nên không biết khóa nào là đúng. Dừng, không ký." >&2; exit 1; }
V=$(sed '1s/^\xEF\xBB\xBF//' chung-thu.txt | tr -d ':[:space:]' | tr 'A-F' 'a-f')
[[ "$V" =~ ^[0-9a-f]{64}$ ]] || { echo "::error::chung-thu.txt phải chỉ có một vân tay SHA-256 gồm 64 ký tự." >&2; exit 1; }
echo "$V"
