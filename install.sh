#!/bin/sh
# HpModem pemasang: jalankan dari laptop, HP root tercolok USB, USB debugging nyala.
set -e
adb wait-for-device
adb shell su -c id | grep -q "uid=0" || { echo "Root tidak terdeteksi. Pasang Magisk dulu, beri izin Shell di tab Superuser."; exit 1; }
adb push scripts/boot-modem.sh scripts/modem-watchdog.sh scripts/modem-web.sh /sdcard/
adb shell su -c "cp /sdcard/boot-modem.sh /sdcard/modem-watchdog.sh /sdcard/modem-web.sh /data/adb/service.d/"
adb shell su -c "chmod 755 /data/adb/service.d/boot-modem.sh /data/adb/service.d/modem-watchdog.sh /data/adb/service.d/modem-web.sh"
adb shell su -c "ls -l /data/adb/service.d/"
echo "Terpasang. Atur nama dan password hotspot di Setelan HP, lalu reboot."
echo "Sesudah reboot: hotspot nyala sendiri, laporan di http://IP_ROUTER:8080"
