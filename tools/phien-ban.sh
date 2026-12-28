#!/usr/bin/env bash
# Đọc số phiên bản từ package.json. BAN: 0.2.1; MA: versionCode của Android, tăng theo số phiên bản (0.2.1 thành 2001)
BAN=$(sed -n 's/^  "version": "\(.*\)",$/\1/p' package.json)
[[ "$BAN" =~ ^(0|[1-9][0-9]{0,2})\.(0|[1-9][0-9]{0,2})\.(0|[1-9][0-9]{0,2})$ ]] || { echo "::error::Phiên bản \"$BAN\" trong package.json phải có dạng 1.2.3"; exit 1; }
MA=$((BASH_REMATCH[1] * 1000000 + BASH_REMATCH[2] * 1000 + BASH_REMATCH[3]))
export BAN MA
