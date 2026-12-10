#!/system/bin/sh
while [ "$(getprop sys.boot_completed)" != "1" ]; do sleep 2; done
sleep 20
mkdir -p /data/adb/hpmodem-panel/cgi-bin
chmod 755 /data/adb/hpmodem-panel/cgi-bin/index.cgi
printf '<meta http-equiv=refresh content="0;url=/cgi-bin/index.cgi">' > /data/adb/hpmodem-panel/index.html
/data/adb/magisk/busybox httpd -p 8080 -h /data/adb/hpmodem-panel
