# HpModem

Ubah HP Android bekas jadi modem hotspot otomatis. Gratis, buat siapa saja.

HP restart atau dinyalakan, semua nyala sendiri: WiFi, hotspot, data seluler, ADB. Hotspot mati di tengah jalan, nyala lagi sendiri. Halaman laporan modem bisa dibuka dari browser HP yang konek hotspot: baterai, suhu, jaringan sumber, perangkat terhubung. Cuma laporan, tidak ada setelan dan tidak ada tombol. Semua data dibaca langsung dari HP, tidak ada angka karangan. Nama dan password hotspot ikut setelan HP itu sendiri, ganti kapan saja di Setelan, reboot berikutnya otomatis ikut, tanpa ubah script dan tanpa password tertulis di script. Password hotspot tersimpan plaintext di file setelan Android HP itu sendiri, itu bawaan Android.

## Syarat

- HP Android dengan root Magisk. Root wajib: script nyala sendiri sesudah reboot, aturan meneruskan internet, dan penjaga cas semuanya butuh root.
- USB debugging nyala, izin Shell diberikan di tab Superuser Magisk.
- Laptop dengan adb buat pemasangan pertama.

## Cara pasang

1. Atur nama dan password hotspot di Setelan HP dulu, sekali saja, keamanan WPA2. Band dipaksa script ke 2,4 GHz biar perangkat lama ikut bisa konek. Password buat panjang dan tidak gampang ditebak.
2. Colok HP ke laptop, clone repo ini, jalankan pemasang:

```bash
git clone https://github.com/agusdwijayanto/HpModem.git
cd HpModem
sh install.sh
```

3. Reboot HP. Tunggu sekitar 2 menit, hotspot muncul sendiri pakai nama dan password dari Setelan.
4. HP lain konek hotspot itu. Halaman laporan: buka rincian jaringan WiFi di HP yang konek, lihat alamat Router, buka `http://IP_ROUTER:8080` di browser.

IP hotspot berubah tiap reboot, itu bawaan Android. Tiap habis reboot lihat alamat Router-nya dulu.

## Halaman laporan

Halaman ini cuma laporan, tidak bisa mengubah apa pun. Jangan bagi password hotspot ke orang yang tidak dipercaya.

Buka `http://IP_ROUTER:8080` dari perangkat yang konek hotspot. Isinya status hotspot, baterai dan suhu, WiFi sumber, operator, data seluler, lama nyala, dan perangkat terhubung.

## Jaga baterai dan suhu

ACC tidak dipasang otomatis oleh installer. Pasang modul ACC (Advanced Charging Controller) manual dari Magisk buat cas berhenti di 90 persen dan jalan lagi di 30 persen, plus jaga suhu. Contoh setelan yang dipakai di HP uji:

```bash
acc 90 30
acc -s max_temp=45 resume_temp=40 shutdown_temp=50
```

Artinya: cas berhenti di 90, jalan lagi di 30. Suhu 45 cas berhenti, turun ke 40 jalan lagi. Suhu 50 HP mati sendiri demi keamanan baterai. Posisi HP jangan tertutup dan jangan kena matahari.

## Kontrol layar dari HP lain

Di HP modem tidak perlu pasang apa-apa. Di HP pengontrol pasang aplikasi Scrcpy Android, konek hotspot HP modem, sambungkan ke IP Router port 5555. Layar HP modem tampil dan bisa disentuh dari HP pengontrol, berguna kalau LCD HP modem rusak.

- Scrcpy Android: https://github.com/dhun2666/scrcpy-client-for-android
- Scrcpy laptop: https://github.com/Genymobile/scrcpy

## Keamanan

ADB port 5555 nyala sendiri sesudah reboot. Perangkat pengontrol yang sudah dikenalkan masuk sendiri, perangkat baru harus disetujui dulu di HP modem. Port 5555 dan halaman laporan 8080 dibatasi script hanya dari hotspot ap0, bukan dari WiFi sumber atau seluler. Tetap jaga password hotspot. Kenalkan HP pengontrol lewat USB dan setujui izin ADB sebelum LCD rusak atau sebelum HP dipakai tanpa layar. Watchdog menyalakan lagi hotspot yang dimatikan manual. Halaman laporan memperlihatkan SSID sumber, IP LAN sumber, operator, dan MAC perangkat aktif ke semua klien hotspot. Jangan bagi password ke orang yang tidak perlu. Kalau sudah terlanjur dibagi, ganti password di Setelan lalu reboot, password lama langsung tidak berlaku.

## Copot

```bash
sh uninstall.sh
```

Lalu reboot. Hotspot tidak nyala sendiri lagi.

## Tanya jawab

Hotspot tidak nyala sesudah reboot: cek script ada di `/data/adb/service.d/` dan izinnya 755. Sebagian HP menolak perintah start-softap, di HP begitu jalur ini tidak jalan.

Hotspot nyala tapi tidak ada internet: cek HP modem konek WiFi sumber atau data seluler SIM. Script meneruskan internet dari mana pun sumbernya, WiFi atau SIM.

Nama hotspot ada tanda kutipnya: sudah ditangani script, tanda kutip dibuang otomatis.

HP mati total baterai habis: nyalakan manual pakai tombol Power sekali, sesudah itu semua balik sendiri. Nyala otomatis dari mati total tergantung HP-nya, sebagian HP menolak.

## HP yang sudah terbukti

- Redmi Note 8 Pro (begonia), Evolution X 11.7 Android 16, Magisk 31.1. LCD rusak, kontrol penuh dari HP lain pakai Scrcpy. Terbukti: hotspot nyala sendiri sesudah reboot, internet dari SIM dan dari repeater WiFi, watchdog menyalakan lagi hotspot yang mati, halaman laporan data real di browser, laptop lama konek sesudah band 2,4 GHz dan WPA2, cas berhenti di 90 persen.

HP kamu jalan? Tambahkan ke daftar ini lewat pull request.


## Asumsi yang cuma teruji di begonia

Nama interface ap0, wlan0, dan jalur data ccmni atau rmnet, lokasi WifiConfigStoreSoftAp.xml, path baterai sysfs, busybox Magisk, dan perintah cmd wifi start-softap bisa beda di HP lain. Cek dulu:

```bash
adb shell su -c "cmd wifi help | grep start-softap"
adb shell su -c "ls /data/misc/apexdata/com.android.wifi/WifiConfigStoreSoftAp.xml /data/misc/wifi/WifiConfigStoreSoftAp.xml"
adb shell su -c "ls /sys/class/power_supply/battery/capacity /sys/class/power_supply/battery/temp /data/adb/magisk/busybox"
adb shell ip -o link
adb shell getprop ro.build.version.release
```

ap0 baru muncul saat hotspot nyala. install.sh butuh Linux, macOS, WSL, atau Git Bash.


## Lisensi

MIT. Pakai, ubah, bagikan, tetap gratis.
