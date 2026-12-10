#!/bin/sh
# HpModem pemasang: jalankan dari laptop, HP root tercolok USB, USB debugging nyala.
set -e
adb wait-for-device
adb shell su -c id | grep -q "uid=0" || { echo "Root tidak terdeteksi. Pasang Magisk dulu, beri izin Shell di tab Superuser."; exit 1; }
adb push scripts/boot-modem.sh scripts/modem-watchdog.sh scripts/modem-panel.sh /sdcard/
adb push panel/index.cgi /sdcard/
adb shell su -c "cp /sdcard/boot-modem.sh /sdcard/modem-watchdog.sh /sdcard/modem-panel.sh /data/adb/service.d/"
adb shell su -c "chmod 755 /data/adb/service.d/boot-modem.sh /data/adb/service.d/modem-watchdog.sh /data/adb/service.d/modem-panel.sh"
adb shell su -c "mkdir -p /data/adb/hpmodem-panel/cgi-bin"
adb shell su -c "cp /sdcard/index.cgi /data/adb/hpmodem-panel/cgi-bin/index.cgi"
adb shell su -c "chmod 755 /data/adb/hpmodem-panel/cgi-bin/index.cgi"
adb shell su -c "ls -l /data/adb/service.d/ /data/adb/hpmodem-panel/cgi-bin/"
echo "Terpasang. Atur nama dan password hotspot di Setelan HP, keamanan WPA2, lalu reboot."
echo "Sesudah reboot: hotspot nyala sendiri, halaman laporan di http://IP_ROUTER:8080"
