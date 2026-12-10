#!/bin/sh
# HpModem pencopot: hapus tiga script dari HP, balik normal sesudah reboot.
set -e
adb wait-for-device
adb shell su -c "rm -f /data/adb/service.d/boot-modem.sh /data/adb/service.d/modem-watchdog.sh /data/adb/service.d/modem-web.sh"
adb shell su -c "ls -l /data/adb/service.d/"
echo "Tercopot. Reboot HP, hotspot tidak nyala sendiri lagi."
