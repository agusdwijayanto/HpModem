#!/system/bin/sh
# HpModem watchdog: hotspot mati, nyalakan lagi sendiri.
while [ "$(getprop sys.boot_completed)" != "1" ]; do sleep 2; done
sleep 90
while true; do
  if ! ip addr show ap0 2>/dev/null | grep -q "inet "; then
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
    APNET=$(ip addr show ap0 | sed -n 's/.*inet \([0-9.]*\)\/24.*/\1/p' | sed 's/\.[0-9]*$/.0\/24/')
    iptables -t nat -C POSTROUTING -s $APNET ! -o ap0 -j MASQUERADE 2>/dev/null || iptables -t nat -A POSTROUTING -s $APNET ! -o ap0 -j MASQUERADE
    iptables -C FORWARD -i ap0 ! -o ap0 -j ACCEPT 2>/dev/null || iptables -A FORWARD -i ap0 ! -o ap0 -j ACCEPT
    iptables -C FORWARD ! -i ap0 -o ap0 -m state --state RELATED,ESTABLISHED -j ACCEPT 2>/dev/null || iptables -A FORWARD ! -i ap0 -o ap0 -m state --state RELATED,ESTABLISHED -j ACCEPT
  fi
  sleep 60
done
