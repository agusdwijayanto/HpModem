#!/system/bin/sh
# HpModem laporan lokal: buka http://IP_ROUTER:8080 dari HP yang konek hotspot.
while [ "$(getprop sys.boot_completed)" != "1" ]; do sleep 2; done
sleep 30
while true; do
  LEVEL=$(cat /sys/class/power_supply/battery/capacity)
  TEMP=$(cat /sys/class/power_supply/battery/temp)
  TEMP=$(echo "$TEMP" | sed 's/\(.*\)\(.\)$/\1.\2/')
  STATUS=$(cat /sys/class/power_supply/battery/status)
  APIP=$(ip addr show ap0 2>/dev/null | sed -n 's/.*inet \([0-9.]*\)\/24.*/\1/p')
  WLANIP=$(ip addr show wlan0 2>/dev/null | sed -n 's/.*inet \([0-9.]*\)\/24.*/\1/p')
  UPTIME=$(cat /proc/uptime | cut -d. -f1)
  BODY="<html><head><meta charset=utf-8><title>HpModem</title></head><body style='font-family:sans-serif'><h2>HpModem</h2><p>Baterai: $LEVEL%</p><p>Suhu: $TEMP C</p><p>Status cas: $STATUS</p><p>IP hotspot: $APIP</p><p>IP WiFi sumber: $WLANIP</p><p>Nyala sejak: $UPTIME detik</p></body></html>"
  printf "HTTP/1.1 200 OK\r\nContent-Type: text/html\r\nContent-Length: %s\r\n\r\n%s" "${#BODY}" "$BODY" | nc -l -p 8080 >/dev/null 2>&1
done
