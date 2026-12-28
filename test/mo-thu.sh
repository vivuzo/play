#!/usr/bin/env bash
# Mở thử APK chính thức (ký bằng khóa tạm) trên máy ảo: cài được, giao diện hiện ra, không văng, không bật gỡ lỗi
set -uo pipefail; P=vn.trongveo.app; mkdir -p anh
adb install -g ra/TrongVeo-*.apk || exit 1
adb logcat -b crash -c; adb shell am start -W -n "$P/.MainActivity"; DAT=0
for i in $(seq 18); do sleep 5; adb shell uiautomator dump /sdcard/m.xml >/dev/null 2>&1; if adb shell cat /sdcard/m.xml 2>/dev/null | grep -q 'Thư viện'; then DAT=1; echo "ĐẠT  giao diện hiện ra"; break; fi; done
sleep 10; adb exec-out screencap -p > anh/chinh-thuc.png
adb shell pidof "$P" || { echo "HỎNG  ứng dụng không còn chạy"; DAT=0; }
if adb logcat -b crash -d | grep -A15 "$P"; then echo "HỎNG  ứng dụng văng"; DAT=0; fi
# Máy ảo google_apis là hệ máy gỡ lỗi (ro.debuggable=1) nên WebView của mọi ứng dụng đều mở cổng; vì vậy kiểm cờ của chính ứng dụng
echo "ro.debuggable=$(adb shell getprop ro.debuggable)"; CO=$(adb shell dumpsys package "$P" | grep -m1 " flags=\["); echo "$CO"
if [ -z "$CO" ] || grep -q " DEBUGGABLE " <<<"$CO"; then echo "HỎNG  ứng dụng còn bật gỡ lỗi"; DAT=0; fi
[ $DAT = 1 ] && echo "ĐẠT  mở thử bản chính thức"
