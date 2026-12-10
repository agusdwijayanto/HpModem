#!/bin/sh
# HpModem pencopot: hapus script dan panel dari HP, balik normal sesudah reboot.
set -e
adb wait-for-device
[ "$(adb devices | grep -c 'device$')" = 1 ] || { echo "Colok tepat satu HP."; exit 1; }
adb shell su -c "rm -f /data/adb/service.d/boot-modem.sh /data/adb/service.d/modem-watchdog.sh /data/adb/service.d/modem-panel.sh /data/adb/service.d/modem-web.sh"
adb shell su -c "rm -rf /data/adb/hpmodem-panel"
adb shell su -c "rm -f /data/local/tmp/boot-modem.sh /data/local/tmp/modem-watchdog.sh /data/local/tmp/modem-panel.sh /data/local/tmp/index.cgi"
adb shell su -c "ls -l /data/adb/service.d/"
echo "Tercopot. HP reboot sekarang, hotspot tidak nyala sendiri lagi."
adb reboot
