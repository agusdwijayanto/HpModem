#!/system/bin/sh
# Panel HpModem: data dibaca langsung dari HP tiap halaman dibuka.
CFG=/data/misc/apexdata/com.android.wifi/WifiConfigStoreSoftAp.xml
[ -f "$CFG" ] || CFG=/data/misc/wifi/WifiConfigStoreSoftAp.xml
BB=/data/adb/magisk/busybox

read_cfg() {
  SSID=$(sed -n 's/.*name="WifiSsid">\([^<]*\)<.*/\1/p' "$CFG" | sed 's/&quot;//g; s/"//g')
  PASS=$(sed -n 's/.*name="Passphrase">\([^<]*\)<.*/\1/p' "$CFG")
  SEC=$(sed -n 's/.*name="SecurityType" value="\([0-9]*\)".*/\1/p' "$CFG")
  case $SEC in 1) MODE=wpa2;; 3) MODE=wpa3;; *) MODE=wpa3_transition;; esac
}

restart_hotspot() {
  read_cfg
  cmd wifi stop-softap >/dev/null 2>&1
  sleep 2
  cmd wifi start-softap "$SSID" $MODE "$PASS" -b 1 >/dev/null 2>&1
  sleep 5
  APNET=$(ip addr show ap0 | sed -n 's/.*inet \([0-9.]*\)\/24.*/\1/p' | sed 's/\.[0-9]*$/.0\/24/')
  iptables -t nat -C POSTROUTING -s $APNET ! -o ap0 -j MASQUERADE 2>/dev/null || iptables -t nat -A POSTROUTING -s $APNET ! -o ap0 -j MASQUERADE
  iptables -C FORWARD -i ap0 ! -o ap0 -j ACCEPT 2>/dev/null || iptables -A FORWARD -i ap0 ! -o ap0 -j ACCEPT
  iptables -C FORWARD ! -i ap0 -o ap0 -m state --state RELATED,ESTABLISHED -j ACCEPT 2>/dev/null || iptables -A FORWARD ! -i ap0 -o ap0 -m state --state RELATED,ESTABLISHED -j ACCEPT
}

urldecode() { printf '%s' "$1" | sed 's/+/ /g; s/%/\\x/g' | xargs -0 printf '%b' 2>/dev/null; }
TOKENFILE=/data/adb/hpmodem-panel/token
[ -s "$TOKENFILE" ] || head -c 16 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$TOKENFILE"
TOKEN=$(cat "$TOKENFILE")
field() { urldecode "$(printf '%s' "$BODY" | tr '&' '\n' | sed -n "s/^$1=//p")"; }

MSG=""
if [ "$REQUEST_METHOD" = "POST" ]; then
  BODY=$(cat)
  if [ "$(field token)" != "$TOKEN" ]; then
    MSG="Token tidak cocok. Muat ulang halaman lalu coba lagi."
  elif [ "$(field action)" = "restart" ]; then
    restart_hotspot; MSG="Hotspot di-restart. Sambung ulang WiFi kalau putus."
  elif [ "$(field action)" = "reboot" ]; then
    MSG="HP reboot. Tunggu hotspot muncul lagi."; (sleep 2; reboot) &
  else
    NEWSSID=$(field ssid); NEWPASS=$(field pass)
    case "$NEWSSID$NEWPASS" in *[!A-Za-z0-9._@\ -]*)
      MSG="Nama dan password hanya huruf, angka, titik, garis bawah, strip, @, dan spasi.";;
    *)
      if [ -n "$NEWSSID" ] && [ ${#NEWSSID} -le 32 ] && [ ${#NEWPASS} -ge 8 ] && [ ${#NEWPASS} -le 63 ]; then
        awk -v ssid="$NEWSSID" -v pass="$NEWPASS" '{gsub(/name="WifiSsid">[^<]*</,"name=\"WifiSsid\">&quot;" ssid "&quot;<"); gsub(/name="Passphrase">[^<]*</,"name=\"Passphrase\">" pass "<"); print}' "$CFG" > "$CFG.tmp" && mv "$CFG.tmp" "$CFG"
        MSG="Setelan tersimpan. Restart hotspot buat menerapkannya."
      else
        MSG="Nama maksimal 32 karakter, password 8 sampai 63 karakter."
      fi;;
    esac
  fi
fi

read_cfg
BATT=$(cat /sys/class/power_supply/battery/capacity 2>/dev/null)
BSTAT=$(cat /sys/class/power_supply/battery/status 2>/dev/null)
TEMPRAW=$(cat /sys/class/power_supply/battery/temp 2>/dev/null)
TEMP=$(awk -v t="$TEMPRAW" 'BEGIN{printf "%.1f", t/10}' 2>/dev/null | sed 's/\./,/')
APIP=$(ip addr show ap0 2>/dev/null | sed -n 's/.*inet \([0-9.]*\)\/24.*/\1/p')
UP=$(awk '{d=int($1/86400);h=int($1%86400/3600);m=int($1%3600/60);printf "%d hari %d jam %d menit",d,h,m}' /proc/uptime)
OPERATOR=$(getprop gsm.operator.alpha)
[ -n "$OPERATOR" ] || OPERATOR=$(getprop gsm.sim.operator.alpha)
WIFISSID=$(cmd wifi status 2>/dev/null | sed -n 's/.*connected to "\([^"]*\)".*/\1/p')
WIFIIP=$(ip addr show wlan0 2>/dev/null | sed -n 's/.*inet \([0-9.]*\)\/[0-9]*.*/\1/p')
[ -n "$WIFISSID" ] || WIFISSID="Tidak konek WiFi"
OPROW=""
[ -n "$OPERATOR" ] && OPROW="<div class=row><span>Operator</span><b>$OPERATOR</b></div>"
MODEL=$(getprop ro.product.model)
ANDROID=$(getprop ro.build.version.release)
DATA=$(settings get global mobile_data 2>/dev/null)
[ "$DATA" = "1" ] && DATA="NYALA" || DATA="MATI"
NEIGH=$(ip neigh show dev ap0 2>/dev/null | grep -E "REACHABLE|DELAY|PROBE")
CLIENTS=$(printf '%s\n' "$NEIGH" | awk 'NF{printf "<div class=row><span>%s</span><span class=mono>%s</span></div>", $1, $3}')
[ -n "$CLIENTS" ] || CLIENTS='<p class=muted>Belum ada perangkat konek.</p>'
NCLIENT=$(printf '%s\n' "$NEIGH" | grep -c .)

printf 'Content-Type: text/html; charset=utf-8\r\n\r\n'
cat <<HTML
<!doctype html><html lang="id"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>HpModem</title>
<style>
*{box-sizing:border-box}body{margin:0;background:#0d1117;color:#e6edf3;font-family:system-ui,sans-serif}
main{max-width:560px;margin:auto;padding:16px 14px 32px}
.top{display:flex;justify-content:space-between;align-items:center;padding:6px 2px 14px}
.top b{font-size:22px}.badge{background:#123524;color:#3fb950;border-radius:6px;padding:3px 8px;font-size:12px;font-family:monospace}
.card{background:#161b22;border:1px solid #30363d;border-radius:14px;padding:16px;margin:0 0 14px}
h2{font-size:13px;letter-spacing:.08em;margin:0 0 12px;color:#c9d1d9}
.ok{color:#3fb950;font-weight:700;font-size:13px;letter-spacing:.06em}
.ssid{font-size:34px;font-weight:800;margin:6px 0}
.mono{font-family:monospace}.muted{color:#8b949e;font-size:13px}
.big{font-size:30px;font-weight:800;color:#3fb950;background:#123524;border-radius:10px;padding:6px 12px;display:inline-block}
.bar{height:8px;background:#30363d;border-radius:99px;overflow:hidden;margin:8px 0}
.bar i{display:block;height:100%;background:#3fb950}
.row{display:flex;justify-content:space-between;gap:12px;padding:8px 0;border-top:1px solid #21262d}
label{display:block;font-size:13px;margin:12px 0 6px}
input{width:100%;padding:13px;border-radius:10px;border:1px solid #30363d;background:#0d1117;color:#e6edf3;font-size:16px}
button,a.btn{display:block;width:100%;padding:15px;border:0;border-radius:10px;font-weight:800;font-size:15px;text-align:center;text-decoration:none;cursor:pointer}
.save{background:#238636;color:#fff;margin-top:14px}
.actions{display:grid;grid-template-columns:1fr 1fr;gap:10px}
.restart{background:#3a2d10;color:#e3b341;border:1px solid #9e6a03}
.reboot{background:#3d1418;color:#f85149;border:1px solid #8e2c34}
.msg{background:#123524;color:#3fb950;border-radius:10px;padding:12px;margin-bottom:14px}
footer{text-align:center;color:#8b949e;font-size:13px}footer a{color:#58a6ff}
</style></head><body><main>
<div class="top"><b>HpModem</b><span class="badge">ROOTED</span></div>
HTML
[ -n "$MSG" ] && printf '<div class="msg">%s</div>' "$MSG"
cat <<HTML
<section class="card"><div class="ok">● HOTSPOT AKTIF</div>
<div class="ssid">$SSID</div><div class="mono">IP: $APIP</div>
<p class="muted">$MODEL · Android $ANDROID</p></section>

<section class="card"><h2>BATERAI &amp; SUHU</h2>
<span class="big">$BATT%</span> <b>Status: $BSTAT</b>
<p class="muted">Target cas ACC 30% sampai 90%, kalau modul ACC terpasang.</p>
<div class="bar"><i style="width:$BATT%"></i></div>
<p>Suhu: <b>$TEMP°C</b> <span class="muted">target ACC 40°C sampai 45°C</span></p></section>

<section class="card"><h2>JARINGAN SUMBER</h2>
<div class="row"><span>WiFi sumber</span><b>$WIFISSID</b></div>
<div class="row"><span>IP WiFi sumber</span><b class="mono">$WIFIIP</b></div>
$OPROW
<div class="row"><span>Data seluler</span><b>$DATA</b></div>
<div class="row"><span>Lama nyala</span><b>$UP</b></div></section>

<section class="card"><h2>PERANGKAT TERHUBUNG ($NCLIENT)</h2>$CLIENTS</section>

<section class="card"><h2>SETELAN HOTSPOT</h2>
<form method="post" action="/cgi-bin/index.cgi"><input type="hidden" name="token" value="$TOKEN">
<label>Nama Hotspot (SSID)</label><input name="ssid" value="$SSID" maxlength="32">
<label>Password baru</label><input name="pass" type="password" minlength="8" placeholder="Minimal 8 karakter">
<button class="save" type="submit">SIMPAN SETELAN</button></form>
<p class="muted">Perubahan berlaku sesudah hotspot di-restart. Password lama tidak ditampilkan.</p></section>

<section class="card"><h2>AKSI &amp; SISTEM</h2>
<div class="actions">
<form method="post" action="/cgi-bin/index.cgi"><input type="hidden" name="token" value="$TOKEN"><input type="hidden" name="action" value="restart"><button class="restart" type="submit">Restart Hotspot</button></form>
<form method="post" action="/cgi-bin/index.cgi" onsubmit="return confirm('Reboot HP sekarang?')"><input type="hidden" name="token" value="$TOKEN"><input type="hidden" name="action" value="reboot"><button class="reboot" type="submit">Reboot HP</button></form>
</div>
<div class="row"><span>Blokir Iklan</span><b>Coming Soon</b></div></section>

<footer>HpModem · Hotspot HP Rooted Rumahan<br>
<a href="https://github.com/agusdwijayanto/HpModem">HpModem di GitHub</a><br>
Hemat · Jujur · Tanpa Scrcpy</footer>
</main></body></html>
HTML
