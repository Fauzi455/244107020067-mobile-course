# Threat Model - Amanah (Week 15)

Dokumen ini adalah threat model ringkas untuk aplikasi **Amanah**
(`id.polinema.jti.week15_secure_mobile`), vault sesi dan catatan mahasiswa
yang menjadi artefak praktikum Secure Mobile Development. Threat model ini
menjadi dasar bagi [`security-review.md`](security-review.md),
[`risk-register.md`](risk-register.md), dan [`privacy-review.md`](privacy-review.md).

## 1. Ruang lingkup dan asumsi

**Dalam lingkup:**

- Aplikasi Flutter `lib/` (konfigurasi, penyimpanan sesi, redaksi log,
  proteksi layar, dan UI empat tab).
- Konfigurasi Android di `android/app/src/main/`: manifest, aturan ekstraksi
  data, network security config, dan `MainActivity.kt`.
- Rantai build rilis: `flutter build apk --release --obfuscate
  --split-debug-info=build/symbols`, signing, dan higiene repositori
  (`.gitignore`, pemindai rahasia).
- Aset yang ditampilkan/diproses saat demo: token sesi sintetis, log
  sintetis, dan catatan demo.

**Di luar lingkup / belum tersedia:**

- Backend autentikasi dan API nyata. Aplikasi memakai sesi demo sintetis
  (`DEMO_ACCESS_*`, `DEMO_REFRESH_*`) dan konfigurasi domain contoh
  `https://api.example.test`.
- Perangkat fisik atau emulator. Tidak ada perangkat `adb` maupun AVD di
  lingkungan verifikasi, sehingga pemeriksaan `run-as`, Keystore nyata, dan
  `FLAG_SECURE` dinamis belum dapat dijalankan.
- Play Console, Firebase, dan layanan distribusi lain.
- iOS/desktop; konfigurasi platform lain belum ditinjau pada minggu ini.

Asumsi desain: **klien tidak dipercaya**. Setiap keputusan otorisasi,
validasi input, rate limiting, dan pencabutan token produksi harus berada di
server. Aplikasi ini hanya lapisan pertahanan klien dan demo yang jujur
tentang batasnya.

## 2. Empat pertanyaan dasar

| Pertanyaan | Jawaban ringkas untuk Amanah |
| --- | --- |
| Apa yang dilindungi? | Token sesi, log yang memuat token/data pribadi, catatan sesi mahasiswa, konfigurasi/rahasia build, artefak rilis, dan reputasi kampus. |
| Siapa yang berpotensi menyalahgunakan? | Penyerang dengan akses fisik ke perangkat tidak terkunci/ter-root, penjahat jaringan publik, pihak yang membaca repo/artefak/backup, dan dependensi pihak ketiga yang bermasalah. |
| Bagaimana jalur serangannya? | Penyimpanan lokal, backup cloud/transfer perangkat, log dan screenshot/recents, clipboard, jaringan (MITM/cleartext), build dan simbol debug, repositori/riwayat Git, serta API yang tidak memeriksa objek. |
| Kontrol apa yang tersedia? | Secure storage OS, redaksi log dan `SafeLog`, manifest/backup/network config, `FLAG_SECURE`, konfigurasi `--dart-define` tervalidasi, pemindai rahasia, obfuscation + split symbols, serta uji unit/widget dan probe statis. |

## 3. Aset

| ID | Aset | Klasifikasi | Lokasi | Mengapa penting |
| --- | --- | --- | --- | --- |
| A-01 | Access token dan refresh token sesi | Terbatas | `SecureSessionVault` (Keystore/Keychain) di perangkat; memori sesi di demo web | Pencurian token berarti pengambilalihan sesi; refresh token berumur panjang. |
| A-02 | Log aplikasi dan data pribadi di dalamnya (email, NIK, nomor telepon, token, signed URL) | Terbatas / konfidensial | Buffer `SafeLog`, panel Log Aman, log sistem saat debug | Log sering bocor lewat screenshot, crash report, atau berbagi file. |
| A-03 | Catatan/sesi mahasiswa di vault | Konfidensial | Aplikasi dan (rencana) backend | Data akademik/pribadi; kebocoran berdampak pada mahasiswa. |
| A-04 | Rahasia dan konfigurasi build | Rahasia (bukan di klien) | `.gitignore`, SecretGuard, AppConfig | API key/keystore yang bocor tidak dapat ditarik kembali; harus dirotasi. |
| A-05 | Artefak rilis (APK, simbol debug, kode Dart terobfuskasi) | Internal | `build/app/outputs/flutter-apk/`, `build/symbols/` | Membongkar APK membantu penyerang memahami logika dan mencari rahasia. |
| A-06 | Konfigurasi API dan endpoint | Internal | `AppConfig` via `--dart-define` | Endpoint salah/HTTP dapat mengalihkan data ke penyerang. |
| A-07 | Layar sesi sensitif (tampilan token tersamarkan, audit) | Terbatas | Tab Sesi | Screenshot, screen recording, dan recents dapat membocorkan isi layar. |
| A-08 | Repositori Git dan rantai pasok dependensi | Internal | Root repo, `pubspec.lock`, `package-lock.json` | Riwayat Git menyimpan rahasia yang pernah ter-commit; paket usang dapat disisipi kode jahat. |

## 4. Aktor dan jalur serangan

| Aktor | Kemampuan | Jalur utama |
| --- | --- | --- |
| Penyerang dengan akses fisik | Memegang perangkat tidak terkunci, dapat me-root atau memakai ADB pada build debug miliknya | Membaca SharedPreferences/file biasa, backup, recents/screenshot, menyalin clipboard. |
| Penjahat jaringan | Menguasai Wi-Fi publik, melakukan MITM | Menyadap HTTP polos, memalsukan sertifikat jika validasi dimatikan. |
| Pembaca repositori/artefak | Mengakses repo, riwayat Git, atau APK | Mencari kunci hardcoded, membaca `kernel_blob`, simbol debug, atau konfigurasi cloud. |
| Pengguna dengan akun sah | Memanggil API langsung di luar aplikasi | IDOR dan pemeriksaan otorisasi yang hanya di klien. |
| Pihak ketiga rantai pasok | Memelihara paket/dependensi | Paket usang atau tidak terpelihara membawa kerentanan. |

## 5. Analisis risiko awal

Skala: **Kemungkinan** (R = rendah, S = sedang, T = tinggi) x **Dampak**
(R, S, T). Tingkat risiko: **Tinggi** (salah satu T atau kombinasi SxS),
**Sedang**, atau **Rendah**. Penilaian ini adalah kondisi **sebelum**
hardening dan menjadi dasar prioritas perbaikan.

| ID | Aset | Ancaman | Jalur | Kemungkinan | Dampak | Risiko awal | OWASP Mobile 2024 | Kontrol yang dituju |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| T-01 | A-01 | Token dibaca dari penyimpanan biasa/backup atau ikut ter-log | Storage, backup, log | T | T | **Tinggi** | M1, M9 | Secure storage tanpa fallback, validasi baca ulang, redaksi log, `allowBackup=false`. |
| T-02 | A-02 | Token/PII bocor melalui log mentah, crash report, atau tangkapan layar | Log, UI | T | T | **Tinggi** | M6, M9 | `LogRedactor` 9 pola, `SafeLog` hanya debug, UI hanya menampilkan hasil tersamarkan, `FLAG_SECURE` pada tab Sesi. |
| T-03 | A-01, A-03 | Backup cloud/transfer perangkat atau adb backup menyalin data sensitif | Backup, storage | S | T | **Tinggi** | M8, M9 | `allowBackup=false`, `fullBackupContent=false`, `dataExtractionRules` (cloud-backup & device-transfer). |
| T-04 | A-01, A-06 | Jaringan menyadap atau memodifikasi lalu lintas karena HTTP polos / CA pengguna dipercaya | Jaringan | S | T | **Tinggi** | M5 | `usesCleartextTraffic=false`, network security config hanya CA sistem, `AppConfig` wajib HTTPS dan menolak kredensial di URL. |
| T-05 | A-04 | Rahasia tertanam di kode/riwayat Git atau berkas cloud ikut ter-commit | Repositori, build | S | T | **Tinggi** | M1, M2 | `--dart-define` hanya untuk konfigurasi non-rahasia, SecretGuard, `.gitignore`, review manual. |
| T-06 | A-05 | APK mudah dibongkar; simbol dan kode Dart terbaca jelas | Artefak rilis | S | S | **Sedang** | M7 | `--obfuscate --split-debug-info`, simbol di luar APK dan di-ignore. |
| T-07 | A-07 | Layar sensitif muncul di recents/screenshot | Layar, OS | S | S | **Sedang** | M6, M8 | `FLAG_SECURE` via MethodChannel saat tab Sesi aktif; dilepas saat keluar/dispose. |
| T-08 | A-03 | Otorisasi hanya di klien, IDOR pada objek catatan | API | S | T | **Tinggi** | M3, M4 | Tidak dapat diperbaiki di klien; wajib otorisasi per objek di server, dicatat sebagai risiko diterima untuk demo. |
| T-09 | A-05, A-08 | Dependensi usang/tidak terpelihara atau izin berlebih | Rantai pasok, manifest | R | S | **Sedang** | M2, M8 | Versi terkunci (`pubspec.lock`), hanya izin INTERNET, audit manual dan probe statis. |
| T-10 | A-01, A-06 | MITM dengan sertifikat palsu pada jaringan yang dikompromikan | Jaringan | R | T | **Sedang** | M5 | TLS validasi bawaan + CA sistem; pinning belum diterapkan dan dicatat sebagai risiko sisa. |

## 6. Kontrol yang diterapkan dan pemetaannya

| Kontrol | Implementasi utama | Bukti verifikasi |
| --- | --- | --- |
| Secure storage | `SecureSessionVault` + `flutter_secure_storage` 11.2.0, namespace `amanah_vault`, lima kunci `amanah.*`; tanpa paket `shared_preferences` | `test/session_vault_test.dart`, `test/session_controller_test.dart`, `security-probe.txt` H-08 |
| Siklus hidup token | Access TTL 15 menit, refresh 7 hari, rotasi mengganti kedua token, logout menghapus semua kunci, verifikasi baca ulang, busy-guard | `test/session_controller_test.dart`, `test/session_tokens_test.dart` |
| Redaksi log | `LogRedactor` 9 aturan (private key, JWT, Bearer, Basic, email, NIK, telepon, hex >=32, signed URL, assignment), idempoten; `SafeLog` meredaksi sebelum menyimpan dan hanya menulis ke log sistem saat `kDebugMode` | `test/log_redactor_test.dart`, `test/safe_log_test.dart`, `security-probe.txt` H-09/H-10 |
| Privasi tampilan log | Token di UI hanya empat karakter terakhir; panel log menampilkan hasil redaksi; contoh log seluruhnya sintetis | `test/session_tokens_test.dart`, `test/widget_test.dart`, screenshot `09-log-mentah.png` dan `10-log-redaksi.png` |
| Proteksi layar | `AndroidScreenGuard` memanggil channel `id.polinema.jti.amanah/security`; `MainActivity.kt` memasang/melepas `FLAG_SECURE`; aktif saat tab Sesi | `test/screen_guard_test.dart`, `test/widget_test.dart`, `security-probe.txt` H-06/H-07 |
| Backup & ekstraksi data | `allowBackup=false`, `fullBackupContent=false`, `dataExtractionRules` untuk Android 12+ | `security-probe.txt` H-01/H-02, `artifacts.txt` (isi APK) |
| Komunikasi | `usesCleartextTraffic=false`, `networkSecurityConfig`, hanya CA sistem, tanpa `debug-overrides`; `AppConfig` menolak HTTP/userinfo/query/fragmen | `security-probe.txt` H-03/H-04/H-11, `test/app_config_test.dart`, `artifacts.txt` |
| Manajemen rahasia | `AppConfig` hanya konfigurasi non-rahasia; SecretGuard memindai repo; `.gitignore` menutup keystore/cloud config/simbol | `secrets.txt`, `test/secret_guard_test.dart`, `security-probe.txt` H-12/H-13 |
| Hardening rilis | Build release `--obfuscate --split-debug-info=build/symbols`; simbol di luar APK; tidak ada `kernel_blob.bin` | `apk-build.txt`, `symbols.txt`, `artifacts.txt`, `signing.txt` |
| Izin & manifest | Hanya `INTERNET` (plus permission internal AndroidX); satu activity launcher exported | `security-probe.txt` H-05, `artifacts.txt` |

## 7. Diagram alur data (ringkas)

```text
[Pengguna] -> UI (Beranda / Sesi / Log Aman / Hardening)
                    |
                    |-- tab Sesi --> ScreenGuard (Android: FLAG_SECURE via MethodChannel)
                    |                     |
                    |                     +--> SecureSessionVault -> flutter_secure_storage
                    |                              (Keystore/Keychain; web demo: MemorySessionVault)
                    |
                    |-- tab Log Aman --> LogRedactor (9 pola) -> SafeLog (buffer memori)
                    |                                         +--> log sistem hanya kDebugMode
                    |
                    +-- konfigurasi --> AppConfig (--dart-define non-rahasia, HTTPS wajib)

[Build] --obfuscate --split-debug-info=build/symbols--> APK (tanpa simbol)
                                                          +--> build/symbols/ (lokal, di-ignore)
```

## 8. Batasan dan peninjauan ulang

- Penilaian **belum** mencakup backend nyata, IDOR, rate limiting, dan
  pencabutan token di server. Semua itu wajib ada sebelum produksi.
- Bukti utama berupa analisis statis, test otomatis, dan isi APK release.
  Verifikasi dinamis di perangkat (Keystore, `run-as`, `FLAG_SECURE`) belum
  dapat dijalankan karena tidak ada perangkat/emulator.
- Threat model ini perlu ditinjau ulang saat: (1) perangkat/emulator
  tersedia, (2) backend autentikasi nyata dihubungkan, (3) sertifikat/domain
  produksi ditetapkan untuk pinning, atau (4) dependensi keamanan diperbarui.
