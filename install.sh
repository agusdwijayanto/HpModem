#!/bin/sh
# HpModem pemasang: jalankan dari laptop, HP root tercolok USB, USB debugging nyala.
set -e
cd "$(dirname "$0")"
[ -d scripts ] && [ -d panel ] || { echo "Jalankan dari folder repo HpModem."; exit 1; }
adb wait-for-device
[ "$(adb devices | grep -c 'device$')" = 1 ] || { echo "Colok tepat satu HP."; exit 1; }
echo "Pasang ke: $(adb shell getprop ro.product.model)"
printf "Lanjut? [y/N] "; read a; [ "$a" = y ] || exit 1
adb shell su -c id | grep -q "uid=0" || { echo "Root tidak terdeteksi. Pasang Magisk dulu, beri izin Shell di tab Superuser."; exit 1; }
adb shell su -c "mkdir -p /data/adb/service.d"
adb shell su -c "[ -x /data/adb/magisk/busybox ]" || { echo "busybox Magisk tidak ada."; exit 1; }
adb push scripts/boot-modem.sh scripts/modem-watchdog.sh scripts/modem-panel.sh /data/local/tmp/
adb push panel/index.cgi /data/local/tmp/
adb shell su -c "cp /data/local/tmp/boot-modem.sh /data/local/tmp/modem-watchdog.sh /data/local/tmp/modem-panel.sh /data/adb/service.d/"
adb shell su -c "chmod 755 /data/adb/service.d/boot-modem.sh /data/adb/service.d/modem-watchdog.sh /data/adb/service.d/modem-panel.sh"
adb shell su -c "mkdir -p /data/adb/hpmodem-panel/cgi-bin"
adb shell su -c "cp /data/local/tmp/index.cgi /data/adb/hpmodem-panel/cgi-bin/index.cgi"
adb shell su -c "chmod 755 /data/adb/hpmodem-panel/cgi-bin/index.cgi"
adb shell su -c "ls -l /data/adb/service.d/ /data/adb/hpmodem-panel/cgi-bin/"
echo "Terpasang. Atur nama dan password hotspot di Setelan HP, keamanan WPA2, lalu reboot."
echo "Sesudah reboot: hotspot nyala sendiri, halaman laporan di http://IP_ROUTER:8080"
