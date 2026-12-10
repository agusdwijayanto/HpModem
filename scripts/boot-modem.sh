#!/system/bin/sh
# HpModem: nyalakan hotspot, data seluler, WiFi, dan ADB sesudah reboot.
# Nama dan password hotspot dibaca dari setelan hotspot HP itu sendiri,
# jadi ganti SSID/password di Setelan otomatis ikut reboot berikutnya.
jaga_port() {
  for t in iptables ip6tables; do
    for p in 5555 8080; do
      $t -C INPUT -p tcp --dport $p ! -i ap0 -j DROP 2>/dev/null || $t -I INPUT -p tcp --dport $p ! -i ap0 -j DROP 2>/dev/null
    done
  done
}
jaga_lan() {
  for n in 10.0.0.0/8 172.16.0.0/12 192.168.0.0/16; do
    iptables -C FORWARD -i ap0 -o wlan0 -d $n -j DROP 2>/dev/null || iptables -I FORWARD -i ap0 -o wlan0 -d $n -j DROP
  done
  iptables -C FORWARD -i ap0 -o wlan0 -p udp --dport 53 -j ACCEPT 2>/dev/null || iptables -I FORWARD -i ap0 -o wlan0 -p udp --dport 53 -j ACCEPT
  iptables -C FORWARD -i ap0 -o wlan0 -p tcp --dport 53 -j ACCEPT 2>/dev/null || iptables -I FORWARD -i ap0 -o wlan0 -p tcp --dport 53 -j ACCEPT
}
atur_nat() {
  APNET=$(ip addr show ap0 2>/dev/null | sed -n 's/.*inet \([0-9.]*\)\/24.*/\1/p' | sed 's/\.[0-9]*$/.0\/24/')
  [ -n "$APNET" ] || return
  iptables -t nat -C POSTROUTING -s $APNET ! -o ap0 -j MASQUERADE 2>/dev/null || iptables -t nat -A POSTROUTING -s $APNET ! -o ap0 -j MASQUERADE
  iptables -C FORWARD -i ap0 ! -o ap0 -j ACCEPT 2>/dev/null || iptables -A FORWARD -i ap0 ! -o ap0 -j ACCEPT
  iptables -C FORWARD ! -i ap0 -o ap0 -m state --state RELATED,ESTABLISHED -j ACCEPT 2>/dev/null || iptables -A FORWARD ! -i ap0 -o ap0 -m state --state RELATED,ESTABLISHED -j ACCEPT
}
unxml() { sed 's/&quot;/"/g; s/&apos;/'"'"'/g; s/&lt;/</g; s/&gt;/>/g; s/&amp;/\&/g'; }
while [ "$(getprop sys.boot_completed)" != "1" ]; do sleep 2; done
sleep 10
exec >>/data/local/tmp/hpmodem.log 2>&1
setprop service.adb.tcp.port 5555
stop adbd
start adbd
svc data enable
cmd wifi set-wifi-enabled enabled
sleep 15
CFG=/data/misc/apexdata/com.android.wifi/WifiConfigStoreSoftAp.xml
[ -f "$CFG" ] || CFG=/data/misc/wifi/WifiConfigStoreSoftAp.xml
[ -f "$CFG" ] || { echo "CFG hotspot tidak ada"; exit 1; }
SSID=$(sed -n 's/.*name="WifiSsid">\([^<]*\)<.*/\1/p' $CFG)
PASS=$(sed -n 's/.*name="Passphrase">\([^<]*\)<.*/\1/p' $CFG)
SEC=$(sed -n 's/.*name="SecurityType" value="\([0-9]*\)".*/\1/p' $CFG)
case $SEC in
  1) MODE=wpa2 ;;
  3) MODE=wpa3 ;;
  *) MODE=wpa3_transition ;;
esac
SSID=$(echo "$SSID" | unxml | sed 's/"//g')
PASS=$(echo "$PASS" | unxml)
[ -n "$SSID" ] && [ ${#PASS} -ge 8 ] || { echo "SSID/PASS hotspot kosong"; exit 1; }
cmd wifi start-softap "$SSID" $MODE "$PASS" -b 2
sleep 10
cmd wifi set-wifi-enabled enabled
for i in $(seq 1 30); do
  ip addr show ap0 2>/dev/null | grep -q "inet " && break
  sleep 2
done
jaga_port
jaga_lan
atur_nat
