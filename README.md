# HpModem

Ubah HP Android bekas jadi modem hotspot otomatis. Gratis, buat siapa saja.

HP restart atau dinyalakan, semua nyala sendiri: WiFi, hotspot, data seluler, ADB. Hotspot mati di tengah jalan, nyala lagi sendiri. Panel setelan modem bisa dibuka dari browser HP yang konek hotspot: baterai, suhu, jaringan sumber, perangkat terhubung, ganti nama dan password, restart hotspot, reboot HP. Semua data dibaca langsung dari HP, tidak ada angka karangan. Nama dan password hotspot ikut setelan HP itu sendiri, ganti kapan saja di Setelan, reboot berikutnya otomatis ikut, tanpa ubah script dan tanpa password tertulis di script. Password hotspot tersimpan plaintext di file setelan Android HP itu sendiri, itu bawaan Android.

## Syarat

- HP Android dengan root Magisk. Root wajib: script nyala sendiri sesudah reboot, aturan meneruskan internet, dan penjaga cas semuanya butuh root.
- USB debugging nyala, izin Shell diberikan di tab Superuser Magisk.
- Laptop dengan adb buat pemasangan pertama.

## Cara pasang

1. Atur nama dan password hotspot di Setelan HP dulu, sekali saja, keamanan WPA2 dan band 2,4 GHz biar perangkat lama ikut bisa konek. Password buat panjang dan tidak gampang ditebak.
2. Colok HP ke laptop, clone repo ini, jalankan pemasang:

```bash
git clone https://github.com/agusdwijayanto/HpModem.git
cd HpModem
sh install.sh
```

3. Reboot HP. Tunggu sekitar 2 menit, hotspot muncul sendiri pakai nama dan password dari Setelan.
4. HP lain konek hotspot itu. Panel setelan: buka rincian jaringan WiFi di HP yang konek, lihat alamat Router, buka `http://IP_ROUTER:8080` di browser.

IP hotspot berubah tiap reboot, itu bawaan Android. Tiap habis reboot lihat alamat Router-nya dulu.

## Panel setelan

Panel tidak pakai login. Siapa pun yang konek hotspot dan membuka panel bisa restart hotspot, reboot HP, dan ganti nama serta password. Token di form hanya menghalangi serangan dari halaman web lain, bukan dari klien hotspot. Jangan bagi password hotspot ke orang yang tidak dipercaya.

Buka `http://IP_ROUTER:8080` dari perangkat yang konek hotspot. Isinya status hotspot, baterai dan suhu, WiFi sumber, operator, data seluler, lama nyala, perangkat terhubung, setelan nama dan password hotspot, restart hotspot, dan reboot HP. Blokir Iklan: Coming Soon.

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

ADB dibuat otomatis lolos tanpa kotak izin, biar kontrol dari HP lain tidak nyangkut. Port ADB 5555 terbuka di semua antarmuka HP, siapa pun yang bisa menjangkau HP bisa mencoba konek. Penjaga utamanya password hotspot dan jaringan tempat HP berada: pemegang password bisa masuk ADB dan kontrol HP modem penuh. Jangan bagi password ke orang yang tidak perlu. Kalau sudah terlanjur dibagi, ganti password di Setelan lalu reboot, password lama langsung tidak berlaku.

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

- Redmi Note 8 Pro (begonia), Evolution X 11.7 Android 16, Magisk 31.1. LCD rusak, kontrol penuh dari HP lain pakai Scrcpy. Terbukti: hotspot nyala sendiri sesudah reboot, internet dari SIM dan dari repeater WiFi, watchdog menyalakan lagi hotspot yang mati, panel setelan data real di browser, laptop lama konek sesudah band 2,4 GHz dan WPA2, cas berhenti di 90 persen.

HP kamu jalan? Tambahkan ke daftar ini lewat pull request.

## Lisensi

MIT. Pakai, ubah, bagikan, tetap gratis.
