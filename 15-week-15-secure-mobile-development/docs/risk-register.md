# Risk Register - Amanah (Week 15)

Register ini mencatat risiko sisa setelah hardening, keputusan yang diambil
(mitigasi lanjutan, diterima, atau dialihkan), justifikasinya, dan pemicu
peninjauan ulang. Register melengkapi [`threat-model.md`](threat-model.md)
(risiko awal) dan [`security-review.md`](security-review.md) (temuan dan
bukti). Keputusan "diterima" di sini **bukan** klaim bahwa risiko sudah
hilang; risiko tersebut diketahui, dibatasi, dan tidak boleh diabaikan saat
aplikasi naik ke produksi.

## 1. Skala dan kriteria keputusan

- **Kemungkinan**: Rendah (R), Sedang (S), Tinggi (T).
- **Dampak**: Rendah (R), Sedang (S), Tinggi (T).
- **Tingkat**: Tinggi bila dampak tinggi dan kemungkinan minimal sedang,
  atau kemungkinan tinggi dan dampak minimal sedang; Sedang untuk kombinasi
  lain yang tidak rendah; Rendah bila keduanya rendah.
- **Keputusan**:
  - **Mitigasi** - kontrol sudah diterapkan dan diverifikasi; risiko sisa
    dipantau.
  - **Diterima** - dampak/beban perbaikan saat ini melebihi manfaat untuk
    konteks praktikum, dengan batasan penggunaan yang tegas dan rencana
    tindak lanjut.
  - **Ditunda** - perbaikan disetujui secara teknis tetapi bergantung pada
    sumber daya yang belum tersedia (perangkat, backend, domain nyata).

## 2. Ringkasan risiko sisa

| ID | Risiko sisa | Terkait | Kem. | Dampak | Tingkat | Keputusan | Status |
| --- | --- | --- | --- | --- | --- | --- | --- |
| R-01 | Bukti dinamis perangkat (Keystore, `run-as`, `FLAG_SECURE`, instalasi APK) belum dijalankan | SEC-001, SEC-005 | S | S | **Sedang** | Ditunda + mitigasi pengganti | Terbuka - menunggu perangkat/emulator |
| R-02 | Tidak ada backend: otorisasi server, IDOR/BOLA, rate limit, dan pencabutan token tidak teruji | SEC-008 | S | T | **Tinggi (untuk produksi)** | Diterima untuk demo; wajib sebelum produksi | Terbuka - di luar lingkup praktikum |
| R-03 | Certificate pinning belum diterapkan | SEC-009 | R | S | **Rendah** | Diterima untuk demo | Terbuka - rencana saat domain nyata tersedia |
| R-04 | APK release ditandatangani debug key lokal | SEC-010 | T (bila diunggah) | T | **Tinggi (bila didistribusikan)** | Diterima hanya untuk artefak praktikum | Terbuka - dilarang diunggah |
| R-05 | Demo web memakai `MemorySessionVault`, bukan Keystore | SEC-001 | S | R (demo tanpa data nyata) | **Rendah** | Diterima + label jujur di UI | Dipantau |
| R-06 | Redaksi berbasis regex dapat melewatkan rahasia yang tidak dikenal atau terpecah antar-baris | SEC-002 | S | S | **Sedang** | Mitigasi berlapis + diterima terbatas | Dipantau |
| R-07 | `FLAG_SECURE` hanya aktif di tab Sesi dan hanya Android; web/iOS tidak terlindungi | SEC-005 | S | S | **Sedang** | Diterima untuk demo; perluas saat platform lain didukung | Dipantau |
| R-08 | Obfuscation bukan enkripsi; pustaka native masih memuat DWARF dan dapat direkayasa balik | SEC-006 | S | S | **Sedang** | Diterima | Dipantau |
| R-09 | Pemindai rahasia dan `flutter pub outdated` manual; false positive/negative mungkin terjadi | SEC-004 | S | S | **Sedang** | Mitigasi + review manual | Dipantau |
| R-10 | Rotasi token hanya lokal (tidak ada pencabutan di server); token sintetis tidak berlaku di API nyata | SEC-008, SEC-001 | S | S | **Sedang** | Diterima untuk demo; wajib di backend nyata | Terbuka |
| R-11 | `androidx.profileinstaller.ProfileInstallReceiver` exported dari AndroidX | SEC-007 | R | R | **Rendah** | Diterima | Dipantau |
| R-12 | Kepatuhan privasi formal (kebijakan privasi, persetujuan, mekanisme penghapusan akun) belum ada | Privacy review | S | S | **Sedang** | Diterima untuk demo tanpa data nyata | Terbuka - wajib sebelum produksi |

## 3. Rincian keputusan

### R-01 - Verifikasi dinamis perangkat belum dijalankan (Sedang, ditunda)

- **Deskripsi**: Tidak ada perangkat `adb` maupun AVD di lingkungan
  verifikasi (`device-check.txt`). Keberhasilan enkripsi Keystore,
  ketiadaan token di `shared_prefs`, dan pemblokiran screenshot/recents oleh
  `FLAG_SECURE` belum dibuktikan di perangkat nyata.
- **Mitigasi yang sudah berjalan**: abstraksi `SessionVault` diuji dengan
  mock `flutter_secure_storage` dan widget test; `screen_guard_test`
  memverifikasi nama channel dan metode native; probe statis memeriksa
  `MainActivity.kt`; isi APK diverifikasi memuat atribut manifest dan
  resource keamanan.
- **Keputusan**: **Ditunda** karena tidak ada perangkat/emulator yang sah
  untuk dipakai. Tidak ada bukti dinamis yang dibuat-buat.
- **Batasan penggunaan**: Hasil tidak boleh diklaim sebagai bukti enkripsi
  perangkat atau uji `FLAG_SECURE` dinamis. Sebelum produksi, jalankan
  rencana pengujian di `security-review.md` bagian 6 pada perangkat sendiri.
- **Pemicu tinjau ulang**: tersedia emulator/perangkat; sebelum rilis beta.

### R-02 - Otorisasi server dan IDOR tidak dapat diuji (Tinggi untuk produksi, diterima untuk demo)

- **Deskripsi**: Aplikasi hanya klien demo dengan token sintetis. Tidak ada
  server yang memvalidasi identitas, memeriksa kepemilikan objek, membatasi
  laju permintaan, atau mencabut token.
- **Justifikasi penerimaan**: Praktikum ini berfokus pada hardening klien;
  tidak ada backend, kredensial, atau data nyata yang disediakan. Membangun
  server tiruan tanpa uji keamanan nyata justru dapat memberi rasa aman
  palsu. UI dan dokumen menyatakan batas ini secara eksplisit.
- **Kontrol pengganti saat ini**: `AppConfig` mewajibkan HTTPS dan menolak
  kredensial di URL; error UI generik; tidak ada data pribadi nyata.
- **Tindak lanjut wajib sebelum produksi**: otorisasi per objek di server
  (bukan hanya ID tidak mudah ditebak), uji negatif IDOR/BOLA untuk
  pengguna berbeda, rate limiting, validasi input server, audit log,
  pencabutan refresh token saat logout/ganti perangkat, rotasi refresh
  token oleh server, dan uji 401/403/revoked.
- **Pemicu tinjau ulang**: dimulainya pengembangan backend atau integrasi
  API nyata.

### R-03 - Certificate pinning belum diterapkan (Rendah, diterima)

- **Deskripsi**: Aplikasi mengandalkan TLS bawaan dan CA sistem, belum
  melakukan pinning sertifikat/CA. MITM dengan CA yang dipercaya sistem
  (misalnya perangkat yang dikompromikan) tidak terdeteksi.
- **Justifikasi penerimaan**: Domain konfigurasi adalah `api.example.test`
  yang bukan milik pengembang; tidak ada sertifikat nyata, backup pin,
  atau prosedur rotasi. Pinning pada domain yang tidak dikendalikan
  melanggar pedoman modul dan berisiko memutus aplikasi saat rotasi.
- **Kontrol pengganti**: cleartext ditolak di manifest dan network security
  config, hanya CA sistem yang dipercaya, tidak ada `debug-overrides`,
  `AppConfig` menolak HTTP/userinfo.
- **Tindak lanjut**: saat domain dan sertifikat produksi tersedia, terapkan
  pinning CA dengan minimal dua pin (utama + backup), simpan sebagai aset,
  uji jalur gagal (sertifikat tidak dikenal harus ditolak), dokumentasikan
  masa berlaku dan rencana rotasi. Jangan mem-pin domain pihak ketiga.
- **Pemicu tinjau ulang**: domain produksi ditetapkan; sebelum rilis beta.

### R-04 - Debug signing key pada APK release (Tinggi bila didistribusikan, diterima untuk praktikum)

- **Deskripsi**: `apksigner` menunjukkan sertifikat `CN=Android Debug`.
  Siapa pun dapat membuat APK dengan identitas yang sama; aplikasi tidak
  dapat diperbarui dengan aman melalui Play Store.
- **Justifikasi penerimaan**: Artefak hanya untuk verifikasi lokal dan
  bukti praktikum, bukan distribusi. Membuat upload key di repo dilarang
  dan Play Console tidak tersedia.
- **Batasan tegas**: APK di `build/app/outputs/flutter-apk/` **bukan
  artefak siap unggah** dan tidak boleh dibagikan sebagai rilis. Berkas
  `key.properties`, `*.jks`, `*.keystore`, `*.p12` di-ignore dan tidak ada
  di repo.
- **Tindak lanjut**: buat upload key di luar repo/CI secret, gunakan Play
  App Signing, aktifkan skema v2+ (sudah v2), dan verifikasi ulang dengan
  `apksigner`.
- **Pemicu tinjau ulang**: sebelum unggah ke Play Store atau distribusi
  beta nyata.

### R-05 - Demo web memakai memori sesi (Rendah, diterima dengan label)

- **Deskripsi**: Di web, `main.dart` memilih `MemorySessionVault`; token
  hanya hidup di memori tab dan hilang saat refresh. Web tidak memiliki
  padanan Keystore Android.
- **Justifikasi**: Screenshot dan demo web tidak memerlukan persistensi
  lintas-refresh dan tidak boleh berpura-pura memakai Keystore. UI
  menampilkan label "Demo memori sesi (web)" dan chip `TIDAK DI WEB` pada
  tab Sesi; hard tab menjelaskan bahwa screenshot web tidak membuktikan
  enkripsi perangkat.
- **Pemicu tinjau ulang**: bila aplikasi web dipakai untuk data nyata.

### R-06 - Keterbatasan redaksi berbasis regex (Sedang, dipantau)

- **Deskripsi**: `LogRedactor` hanya mengenali 9 pola. Rahasia dengan format
  lain, terpecah antar-baris, di-encode, atau disamarkan sebagian dapat
  lolos. Redaksi adalah lapisan pertahanan, bukan izin mencatat rahasia.
- **Mitigasi**: prinsip "jangan catat rahasia" tetap berlaku; 0
  `print`/`debugPrint` di `lib/`; log sistem hanya `kDebugMode`; test
  mencakup tiap kategori dan idempotensi; `SafeLog` selalu meredaksi
  sebelum menyimpan/mengirim.
- **Keputusan**: Diterima terbatas untuk demo. Untuk produksi: tambah
  larangan mencatat field sensitif di level pemanggil, structured logging
  dengan allowlist field, tinjauan log berkala, dan test untuk format baru.
- **Pemicu tinjau ulang**: penambahan sumber log baru atau integrasi crash
  reporting.

### R-07 - Cakupan `FLAG_SECURE` terbatas (Sedang, diterima untuk demo)

- **Deskripsi**: `FLAG_SECURE` hanya dipasang saat tab Sesi aktif di
  Android; tab lain, web, dan iOS tidak terlindungi. Di web, proteksi
  layar tidak dapat dijamin.
- **Justifikasi**: Hanya tab Sesi yang menampilkan informasi sesi; tab lain
  berisi konten non-sensitif/demo. Platform yang didukung praktikum adalah
  Android; web hanya media screenshot.
- **Tindak lanjut**: evaluasi kebutuhan proteksi untuk tab Beranda/Log
  jika memuat data nyata; gunakan padanan iOS (misalnya blur saat
  background) bila iOS didukung; uji dinamis saat perangkat tersedia.
- **Pemicu tinjau ulang**: data nyata ditampilkan di tab lain atau platform
  lain ditambahkan.

### R-08 - Obfuscation bukan enkripsi (Sedang, diterima)

- **Deskripsi**: Obfuscation Dart dan pemisahan simbol menyulitkan
  pembacaan, tetapi kode tetap dapat direkayasa balik. Build juga
  mengeluarkan peringatan DWARF dari pustaka native engine Flutter
  (`libflutter.so`), yang tidak ditulis aplikasi.
- **Justifikasi**: Tidak ada rahasia yang disimpan di klien; keamanan
  bergantung pada kontrol OS dan (nanti) server. Nilai `--dart-define`
  hanya konfigurasi non-rahasia. Simbol di `build/symbols/` di-ignore dan
  tidak masuk APK.
- **Tindak lanjut**: tetap memakai obfuscation + split symbols; jangan
  menaruh rahasia di klien; pertimbangkan `--strip` saat toolchain
  mendukung untuk mengurangi DWARF native.
- **Pemicu tinjau ulang**: penambahan logika bisnis sensitif di klien atau
  peningkatan toolchain Flutter.

### R-09 - Keterbatasan pemindai rahasia dan audit dependensi (Sedang, dipantau)

- **Deskripsi**: `SecretGuard` adalah pemindai pola sederhana dan memberi
  pengecualian pada baris berpenanda sintetis (`sintetis`, `contoh`,
  `demo_`, `example.test`, `[redacted]`, `your_`). Penyerang yang menaruh
  rahasia dengan penanda itu dapat lolos. Versi dependensi dikunci di
  `pubspec.lock`/`package-lock.json`, tetapi audit kerentanan otomatis
  (mis. `dart pub outdated`, Dependabot) belum menjadi gerbang CI.
- **Mitigasi**: review manual tetap dilakukan; pengecualian sintetis hanya
  untuk kebutuhan demo; seluruh berkas repo dipindai di lokal dan CI;
  jumlah temuan terakhir 0 (lihat `secrets.txt`).
- **Tindak lanjut**: tambahkan `flutter pub outdated` berkala, audit
  dependensi otomatis, dan tinjau setiap paket baru sebelum menambah.
- **Pemicu tinjau ulang**: penambahan dependensi atau pembaruan paket
  keamanan.

### R-10 - Rotasi token hanya lokal (Sedang, diterima untuk demo)

- **Deskripsi**: `SessionController.rotateToken()` membuat token sintetis
  baru dan menyimpannya ulang, tetapi tidak ada server yang mencabut token
  lama. Menghapus token di klien saja tidak membatalkan sesi di server.
- **Justifikasi**: Tidak ada backend autentikasi nyata. Yang diuji adalah
  siklus hidup lokal: access 15 menit, refresh 7 hari, verifikasi baca
  ulang setelah simpan/rotasi, logout menghapus semua kunci, audit dibatasi
  12 entri dan tidak memuat token.
- **Tindak lanjut**: sinkronkan rotasi dan pencabutan dengan server,
  deteksi reuse refresh token, cabut semua token saat logout/ganti
  perangkat, dan uji respons 401/403/refresh gagal.
- **Pemicu tinjau ulang**: integrasi backend autentikasi.

### R-11 - `ProfileInstallReceiver` dari AndroidX (Rendah, diterima)

- **Deskripsi**: Hasil merge manifest menyertakan
  `androidx.profileinstaller.ProfileInstallReceiver` dengan
  `android:exported="true"`, dilindungi `android.permission.DUMP` (signature
  level). Ini bawaan pustaka AndroidX, bukan komponen buatan aplikasi.
- **Justifikasi**: Hanya sistem yang memegang permission DUMP dapat
  memanggilnya; menghapusnya berisiko merusak profil baseline AndroidX.
  Satu-satunya komponen exported milik aplikasi adalah `MainActivity`
  launcher.
- **Tindak lanjut**: pantau pembaruan AndroidX; tinjau ulang bila ada
  komponen exported baru di manifest hasil merge.
- **Pemicu tinjau ulang**: perubahan dependensi atau Android Gradle Plugin.

### R-12 - Kepatuhan privasi formal belum lengkap (Sedang, diterima untuk demo tanpa data nyata)

- **Deskripsi**: Belum ada kebijakan privasi dalam aplikasi, alur
  persetujuan, mekanisme penghapusan akun/data, dan penunjukan pengendali
  data. Untuk aplikasi kampus nyata, UU PDP No. 27 Tahun 2022 mewajibkan
  dasar hukum, transparansi, pembatasan tujuan, retensi, dan keamanan.
- **Justifikasi**: Aplikasi hanya memakai data sintetis yang tidak merujuk
  orang nyata; tidak ada analitik, crash reporting, atau pengiriman data ke
  pihak ketiga. Detail ada di [`privacy-review.md`](privacy-review.md).
- **Tindak lanjut**: sebelum memakai data nyata: kebijakan privasi,
  persetujuan yang sesuai konteks, mekanisme akses/koreksi/penghapusan,
  jadwal retensi, DPIA, dan kontrak pemroses data bila memakai layanan
  pihak ketiga.
- **Pemicu tinjau ulang**: penggunaan data nyata atau integrasi layanan
  eksternal.

## 4. Penerimaan risiko dan peninjauan

Dengan mencatat keputusan di atas, pengembang menyatakan bahwa:

1. Artefak ini hanya untuk **demo praktikum/portofolio**, bukan produksi.
2. Tidak ada data pribadi, kredensial, atau token nyata yang diproses.
3. APK dengan debug key tidak akan diunggah atau dibagikan sebagai rilis.
4. Keterbatasan R-01, R-02, R-03, R-04, dan R-12 akan ditutup sebelum
   distribusi nyata.

Register ini ditinjau ulang setiap kali: perangkat/emulator tersedia,
backend diintegrasikan, domain/sertifikat nyata ditetapkan, dependensi
keamanan diperbarui, atau terjadi perubahan pada aset yang dilindungi.
