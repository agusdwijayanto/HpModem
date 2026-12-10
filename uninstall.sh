#!/bin/sh
# HpModem pencopot: hapus script dan panel dari HP, balik normal sesudah reboot.
set -e
adb wait-for-device
adb shell su -c "rm -f /data/adb/service.d/boot-modem.sh /data/adb/service.d/modem-watchdog.sh /data/adb/service.d/modem-panel.sh /data/adb/service.d/modem-web.sh"
adb shell su -c "for p in $(ps -A | grep -E "modem-watchdog|httpd" | grep -v grep | awk '{print $2}'); do kill $p 2>/dev/null; done; setprop service.adb.tcp.port -1; stop adbd; start adbd"
adb shell su -c "rm -rf /data/adb/hpmodem-panel"
adb shell su -c "rm -f /sdcard/boot-modem.sh /sdcard/modem-watchdog.sh /sdcard/modem-panel.sh /sdcard/index.cgi"
adb shell su -c "ls -l /data/adb/service.d/"
echo "Tercopot. Reboot HP, hotspot tidak nyala sendiri lagi."
