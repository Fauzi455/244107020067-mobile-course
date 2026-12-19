# AI-Assisted Review - Amanah (Week 15)

Dokumen ini mencatat peran AI sebagai asisten review, bukan pengambil
keputusan. Semua saran AI diverifikasi terhadap kode, dokumentasi paket,
test, dan artefak yang benar-benar ada. Tidak ada token nyata, kredensial,
URL privat, nama pengguna, atau data pribadi yang dimasukkan ke prompt AI.

## 1. Batas penggunaan dan data yang disamarkan

- Konteks yang diberikan ke AI hanya potongan kode aplikasi sendiri dan
  contoh log sintetis dari `DemoLogSamples.raw`.
- Nilai sensitif pada contoh log sudah berupa placeholder:
  `DEMO_ACCESS_TOKEN_SINTETIS`, `DEMO_SIGNATURE`, `DEMO_PASSWORD`,
  `DEMO_API_KEY`, `mahasiswa@example.test`, `0000000000000000`,
  `0800-0000-0000`, dan ID hex `0123456789abcdef0123456789abcdef`.
- Domain yang dipakai adalah domain khusus pengujian `example.test` yang
  bukan milik siapa pun, bukan URL layanan kampus.
- AI tidak diberi akses ke keystore, `key.properties`, `google-services.json`,
  atau akun layanan; berkas seperti itu memang tidak ada di repo.

## 2. Prompt review yang dipakai (diringkas)

```text
Peran: reviewer keamanan aplikasi mobile.

Konteks: aplikasi Flutter (Dart 3, Material 3) untuk vault sesi. Konfigurasi
lewat --dart-define, target Android (minSdk 24, targetSdk 36) dan web demo.
Rencana penyimpanan memakai flutter_secure_storage 11.x. Belum ada backend
nyata; data hanya sintetis.

Tugas: petakan potongan kode berikut ke OWASP Mobile Top 10 (2024).
Untuk setiap temuan berikan: kategori, alasan, dampak, bukti yang perlu
diperiksa, dan langkah verifikasi. Tandai ketidakpastian. Jangan mengarang
API atau perilaku paket.

Kode (disamarkan):
- AppConfig membaca API_BASE_URL dan APP_ENV lewat String.fromEnvironment.
- SessionController menyimpan token demo ke SessionVault dan menampilkannya.
- Contoh log sintetis: [8 baris placeholder di atas].
- Manifest scaffold Flutter tanpa atribut keamanan tambahan.
```

Prompt di atas mengikuti tantangan modul (review awal, hipotesis yang harus
diuji) dan tidak meminta AI menulis bukti pengujian atau mengarang hasil.

## 3. Hipotesis AI dan hasil verifikasi

| # | Hipotesis / saran AI | Kategori OWASP | Verifikasi yang dilakukan | Keputusan |
| --- | --- | --- | --- | --- |
| 1 | Token sesi di penyimpanan biasa dapat dibaca lewat `run-as`/backup; pindahkan ke `flutter_secure_storage` dengan abstraksi vault. | M1, M9 | Cek `pubspec.lock` (11.2.0), API `AndroidOptions(storageNamespace: ...)`, mock storage di test, probe H-08. | **Diterima dan diterapkan** di `SecureSessionVault` + `MemorySessionVault` untuk web. |
| 2 | `encryptedSharedPreferences: true` wajib disetel untuk enkripsi di Android. | M9 | Diperiksa terhadap API `flutter_secure_storage` 11.2.0: opsi yang dipakai adalah `storageNamespace`; versi ini memakai RSA-OAEP key wrap + AES-GCM secara bawaan, bukan flag lama dari contoh modul. | **Ditolak/disesuaikan** - contoh `encryptedSharedPreferences` tidak dipakai; yang dipasang `AndroidOptions(storageNamespace: 'amanah_vault')` dan diverifikasi lewat test serta H-08. |
| 3 | `allowBackup="false"` saja cukup untuk menghentikan backup. | M8 | Cek aturan Android 12+: `fullBackupContent` dan `dataExtractionRules` tetap diperlukan; isi APK diperiksa dengan `aapt dump xmltree` (H-01/H-02). | **Diterima sebagian** - ditambah `fullBackupContent="false"` dan `dataExtractionRules.xml` untuk cloud-backup dan device-transfer. |
| 4 | `usesCleartextTraffic="false"` saja menutup HTTP. | M5 | Cek network security config; ditambah base-config + domain-config tanpa cleartext, hanya CA sistem, tanpa `debug-overrides`; probe H-03/H-04. | **Diterima sebagian** - konfigurasi jaringan dilengkapi; `AppConfig` juga menolak HTTP/userinfo/query/fragmen. |
| 5 | Log mentah memuat token/PII; redaksi berbasis regex dapat membantu, tetapi jangan izinkan log rahasia. | M6, M9 | 9 aturan `LogRedactor` diuji per kategori; hitungan 9 pada contoh; idempoten; `SafeLog` meredaksi sebelum menyimpan; log sistem hanya `kDebugMode`; 0 `print`/`debugPrint` (H-09/H-10). | **Diterima** dengan prinsip "redaksi adalah lapisan pertahanan, bukan izin mencatat rahasia". |
| 6 | Tampilkan token utuh saat debug untuk memudahkan pemeriksaan. | M1 | Bertentangan dengan tujuan keamanan; UI hanya menampilkan empat karakter terakhir; widget test memeriksa token utuh tidak tampil. | **Ditolak** - token tidak pernah utuh di UI, log, atau clipboard. |
| 7 | Gunakan `print`/`debugPrint` saat debug lalu hapus nanti. | M6 | Diganti `SafeLog` yang selalu meredaksi dan hanya menulis `dart:developer` bila `kDebugMode`; `security_probe` memastikan tidak ada `print`/`debugPrint`. | **Ditolak** - diganti desain `SafeLog`. |
| 8 | Terapkan certificate pinning sekarang dengan sertifikat self-signed untuk `api.example.test`. | M5 | Domain contoh tidak dikendalikan pengembang; tidak ada sertifikat, backup pin, atau rotasi. Modul melarang mem-pin domain pihak ketiga. | **Ditolak** - batasi ke TLS + CA sistem; pinning dicatat sebagai R-03 dengan rencana saat domain nyata tersedia. |
| 9 | Aktifkan `FLAG_SECURE` di seluruh aplikasi supaya aman. | M6, M8 | Kebutuhan hanya pada tab Sesi; `HomeShell` mengaktifkan saat masuk dan melepas saat keluar/dispose; guard nonaktif di web berlabel jujur. | **Disesuaikan** - hanya tab Sesi; cakupan terbatas dicatat di R-07. |
| 10 | Simpan token di SharedPreferences untuk demo web agar persisten. | M9 | Menghapus kegunaan demo dan menyamarkan risiko; web memakai `MemorySessionVault` dengan label "Demo memori sesi (web)". | **Ditolak** - tidak ada persistensi token di web. |
| 11 | Buat bukti screenshot untuk dashboard Firebase/Play Console atau uji perangkat. | - | Layanan/perangkat tidak tersedia (`adb devices` kosong, 0 AVD). Modul melarang membuat bukti yang tidak dijalankan. | **Ditolak** - tidak ada bukti palsu; keterbatasan dicatat di R-01/R-02/R-04. |
| 12 | Redaksi Basic auth cukup memakai `\S+`; urutan regex bebas. | M1, M9 | Test menemukan Basic auth base64 dengan `+`, `/`, `=` terpotong dan bug implementasi penggantian grup; regex diperluas ke `[A-Za-z0-9+/=_-]+` dan helper `_expand` ditulis; urutan private key/JWT/auth diuji. | **Dikoreksi** - perbaikan berasal dari test yang gagal, bukan sekadar saran AI. |

## 4. AI Verification Checklist (modul)

| Pertanyaan | Jawaban untuk Amanah |
| --- | --- |
| Apakah temuan merujuk kode yang benar-benar ada pada versi saat ini? | Ya. Setiap temuan dipetakan ke berkas nyata (`app_config.dart`, `log_redactor.dart`, `safe_log.dart`, `secure_session_vault.dart`, `AndroidManifest.xml`, `network_security_config.xml`, `MainActivity.kt`) dan diverifikasi lewat test/probe. |
| Apakah ada false positive akibat konteks yang tidak lengkap? | Ada. Contohnya klaim bahwa `encryptedSharedPreferences: true` wajib (tidak berlaku untuk opsi yang dipakai di v11.2.0) dan klaim `allowBackup=false` sudah cukup (tidak mencakup Android 12+). Keduanya dikoreksi setelah cek dokumentasi/aturan platform. |
| Apakah ada false negative yang tidak disebutkan AI? | Ada. AI tidak menyebut `fullBackupContent`/`dataExtractionRules` secara spesifik, kemungkinan bypass redaksi lewat rahasia yang terpecah antar-baris, dan batas cakupan `FLAG_SECURE` di web/tab lain. Ketiganya ditambahkan ke analisis dan risk register (R-06, R-07). |
| Apakah rekomendasi masih berlaku untuk versi paket yang digunakan? | Diperiksa pada `pubspec.lock`: `flutter_secure_storage` 11.2.0, Flutter 3.50.1, Dart 3.14.0, `flutter_lints` 6.0.0. Opsi `encryptedSharedPreferences` dari contoh lama tidak dipakai. |
| Apakah perbaikan berpotensi menimbulkan risiko baru? | Ya, dicatat: obfuscation + split symbols menyulitkan symbolication (mitigasi: `build/symbols/` disimpan lokal dan di-ignore, prosedur `flutter symbolize` didokumentasikan); `FLAG_SECURE` hanya tab Sesi; menolak URL dengan query dapat menolak konfigurasi yang tidak biasa (disengaja untuk demo); `SafeLog` hanya debug sehingga tidak ada log di release (sesuai tujuan privasi). |
| Apakah tersedia test, bukti reproduksi, atau dokumentasi resmi yang mendukung? | Ya. 74 test lulus, coverage 98.87%, probe 14/14, secret scan 0 temuan, isi APK dianalisis dengan `aapt`/`apksigner`; dokumentasi API `flutter_secure_storage` dan aturan Android menjadi rujukan. |
| Apakah prompt bebas dari rahasia dan data pribadi? | Ya. Hanya placeholder `DEMO_*`, `example.test`, NIK nol, nomor `0800`, dan ID hex contoh yang tidak dipakai layanan nyata. |

## 5. Kesalahan AI yang ditemukan dan diperbaiki lewat test

1. **Penggantian grup regex** - implementasi awal memakai `Match.expand`, yang
   tidak tersedia pada `Match` di Dart; test redaksi gagal. Diperbaiki
   dengan helper `_expand(template, match)` yang mengganti `$1`, `$2`, dst.
2. **Basic auth terpotong** - pola awal berhenti pada `+`, `/`, atau `=`.
   Test dengan kredensial sintetis base64 menunjukkan sisa karakter bocor;
   pola diperluas dan diuji ulang.
3. **Overflow UI pada lebar 390** - `MetricTile` meluap pada layar mobile;
   rasio kartu dan `maxLines`/ellipsis diperbaiki, lalu diuji dengan widget
   test viewport 390x780 yang menggulir semua tab sampai bawah.
4. **Assertion test yang salah target** - test awal mengharapkan label
   `[JWT]` padahal pola Bearer lebih dulu cocok dan menghasilkan
   `[BEARER]`; assertion disesuaikan dengan perilaku yang benar dan
   diverifikasi ulang terhadap aturan yang diinginkan (token tidak bocor).

## 6. Keputusan manusia atas keluaran AI

- **Diadopsi setelah verifikasi**: abstraksi `SessionVault`, redaksi
  berlapis + `SafeLog`, atribut backup/cleartext/network config, validasi
  `AppConfig`, `FLAG_SECURE` via MethodChannel, obfuscation + split symbols,
  pemindai rahasia, dan dokumentasi bukti.
- **Ditolak setelah verifikasi**: flag `encryptedSharedPreferences` lama,
  pinning pada domain contoh, persistensi token web, menampilkan token utuh
  saat debug, bukti dinamis/cloud yang tidak dapat dijalankan, dan
  `print`/`debugPrint`.
- **Dikoreksi**: cakupan backup Android 12+, regex Basic auth, penggantian
  grup regex, cakupan `FLAG_SECURE`, dan dokumentasi risiko sisa.

Keputusan akhir tetap milik manusia: tidak ada klaim keamanan yang
melebihi bukti yang tersedia, dan semua risiko yang diterima dijelaskan
eksplisit di [`risk-register.md`](risk-register.md).
