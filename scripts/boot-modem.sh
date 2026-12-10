#!/system/bin/sh
# HpModem: nyalakan hotspot, data seluler, WiFi, dan ADB sesudah reboot.
# Nama dan password hotspot dibaca dari setelan hotspot HP itu sendiri,
# jadi ganti SSID/password di Setelan otomatis ikut reboot berikutnya.
while [ "$(getprop sys.boot_completed)" != "1" ]; do sleep 2; done
sleep 10
setprop ro.adb.secure 0
setprop service.adb.tcp.port 5555
stop adbd
start adbd
cmd phone data enable
cmd wifi set-wifi-enabled enabled
sleep 15
CFG=/data/misc/apexdata/com.android.wifi/WifiConfigStoreSoftAp.xml
[ -f "$CFG" ] || CFG=/data/misc/wifi/WifiConfigStoreSoftAp.xml
SSID=$(sed -n 's/.*name="WifiSsid">\([^<]*\)<.*/\1/p' $CFG)
PASS=$(sed -n 's/.*name="Passphrase">\([^<]*\)<.*/\1/p' $CFG)
SEC=$(sed -n 's/.*name="SecurityType" value="\([0-9]*\)".*/\1/p' $CFG)
case $SEC in
  1) MODE=wpa2 ;;
  3) MODE=wpa3 ;;
  *) MODE=wpa3_transition ;;
esac
SSID=$(echo "$SSID" | sed 's/&quot;//g; s/"//g')
cmd wifi start-softap "$SSID" $MODE "$PASS" -b 2
sleep 10
cmd wifi set-wifi-enabled enabled
for i in $(seq 1 30); do
  ip addr show wlan0 | grep -q "inet " && break
  sleep 2
done
APNET=$(ip addr show ap0 | sed -n 's/.*inet \([0-9.]*\)\/24.*/\1/p' | sed 's/\.[0-9]*$/.0\/24/')
iptables -t nat -A POSTROUTING -s $APNET ! -o ap0 -j MASQUERADE
iptables -A FORWARD -i ap0 ! -o ap0 -j ACCEPT
iptables -A FORWARD ! -i ap0 -o ap0 -m state --state RELATED,ESTABLISHED -j ACCEPT
