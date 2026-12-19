# Security Review - Amanah (Week 15)

Review ini meninjau aplikasi **Amanah**
(`id.polinema.jti.week15_secure_mobile`) beserta konfigurasi Android, build
release, dan higiene repositorinya. Metode yang dipakai mengikuti alur
review: inventaris, review statis, uji otomatis, analisis artefak rilis,
lalu pencatatan risiko sisa. Semua bukti teks berada di
[`docs/verification/`](verification/) dan gambar di
[`../screenshots/`](../screenshots/).

> **Catatan kejujuran bukti "sebelum".** Proyek dibangun dari scaffold
> Flutter baru pada minggu ini. Karena itu "sebelum" berarti perilaku
> bawaan scaffold Flutter atau desain tanpa kontrol (misalnya token di
> memori/SharedPreferences, `print` log mentah, manifest default
> `allowBackup=true`, HTTP diizinkan, konfigurasi hardcoded), bukan commit
> historis terpisah. Perilaku sebelum tersebut direproduksi oleh contoh
> log mentah di layar Log Aman dan oleh test negatif untuk setiap aturan.
> Tidak ada perangkat/emulator, backend nyata, atau layanan cloud yang
> dipakai, sehingga tidak ada bukti dinamis perangkat yang dibuat-buat.

## 1. Inventaris

| Komponen | Isi |
| --- | --- |
| Entry point | `lib/main.dart`, `lib/app.dart` - memilih `SecureSessionVault` di perangkat dan `MemorySessionVault` di web demo. |
| Core keamanan | `app_config.dart`, `log_redactor.dart`, `safe_log.dart`, `screen_guard.dart`, `secret_guard.dart`, `session_tokens.dart`. |
| Data & domain | `secure_session_vault.dart`, `session_vault.dart`, `session_controller.dart`, `log_console_controller.dart`, `demo_log_samples.dart`. |
| Presentasi | Empat tab: Beranda, Sesi, Log Aman, Hardening (`lib/presentation/`). |
| Android | `AndroidManifest.xml`, `MainActivity.kt`, `res/xml/network_security_config.xml`, `res/xml/data_extraction_rules.xml`. |
| Dependensi utama | `flutter_secure_storage ^11.2.0`, `material_ui ^1.14.0`, `cupertino_icons ^1.0.8`; dev: `flutter_test`, `flutter_lints ^6.0.0`. Versi terkunci di `pubspec.lock`. |
| Tooling verifikasi | `tool/check_secrets.dart`, `tool/security_probe.dart`, `tool/collect_evidence.ps1`, `tool/serve_web.js`, `tool/screenshot_web.js`, `tool/render_terminal.js`. |
| Data demo | Token sintetis `DEMO_ACCESS_*` / `DEMO_REFRESH_*`, domain `example.test`, NIK nol, nomor `0800-0000-0000`, email `mahasiswa@example.test`. Tidak ada data nyata. |

Endpoint nyata tidak ada: `AppConfig` memakai bawaan
`https://api.example.test` (domain `.test` yang tidak dapat dipakai di
internet publik). Karena itu pengujian jaringan hanya mencakup aturan
konfigurasi dan penolakan input, bukan koneksi ke server nyata.

## 2. Ringkasan hasil verifikasi

| Pemeriksaan | Hasil | Bukti |
| --- | --- | --- |
| Format Dart | 32 berkas diperiksa, 0 berubah | [`format.txt`](verification/format.txt) |
| Analisis statis | `No issues found!` dengan `--fatal-infos` | [`analyze.txt`](verification/analyze.txt) |
| Unit + widget test | 74 pengujian lulus (10 berkas test) | [`test.txt`](verification/test.txt) |
| Coverage baris | 875/885 = **98.87%** | [`coverage.txt`](verification/coverage.txt) |
| Probe keamanan statis | **14/14** kontrol lulus (H-01 s.d. H-14) | [`security-probe.txt`](verification/security-probe.txt) |
| Pemindaian rahasia repo | **0 temuan**, 0 berkas terlarang | [`secrets.txt`](verification/secrets.txt) |
| Pemeriksaan perangkat | `adb devices` kosong, 0 AVD | [`device-check.txt`](verification/device-check.txt) |
| Build web release | `build/web` terbentuk | [`web-build.txt`](verification/web-build.txt) |
| Build APK release | Terobfuskasi, simbol terpisah ke `build/symbols` | [`apk-build.txt`](verification/apk-build.txt) |
| Analisis isi APK | Atribut keamanan manifest/resource ada, 0 entri terlarang, 0 `kernel_blob.bin`, 0 `.symbols` | [`artifacts.txt`](verification/artifacts.txt) |
| Manifest tree | Atribut hasil merge diperiksa | [`manifest-tree.txt`](verification/manifest-tree.txt) |
| Signing APK | `CN=Android Debug`, hanya skema v2, **bukan** artefak unggah | [`signing.txt`](verification/signing.txt) |
| Simbol debug | 3 berkas `.symbols` di `build/symbols/` (tidak ikut APK, di-ignore) | [`symbols.txt`](verification/symbols.txt) |

Cakupan pengujian: 20 berkas `lib/` diuji; 16 berkas 100%, `log_redactor.dart`
95.2%, `secret_guard.dart` 93.7%, `session_controller.dart` 98.1%,
`demo_log_samples.dart` 0% (hanya konstanta data). Rincian per berkas ada di
[`coverage.txt`](verification/coverage.txt).

## 3. Daftar temuan

Format: ID, temuan, bukti, dampak, kemungkinan, severity, mitigasi, status.
Severity mengikuti kombinasi kemungkinan x dampak pada threat model.

### SEC-001 - Token sesi berisiko tersimpan di penyimpanan biasa

| Field | Isi |
| --- | --- |
| **Temuan** | Tanpa abstraksi secure storage, access/refresh token mudah jatuh ke `SharedPreferences`, file JSON, atau memori tanpa perlindungan OS. `SharedPreferences` dapat dibaca pada perangkat root atau lewat backup. |
| **Bukti (sebelum)** | Desain awal/scaffold hanya menyimpan sesi di memori proses; `security-probe` H-08 memeriksa tidak ada `shared_preferences` dan `flutter_secure_storage` terpasang. Contoh token sintetis yang sebelumnya ditampilkan utuh kini hanya terlihat sebagai `DEMO_...` tersamarkan di UI (screenshot `05-sesi-tersimpan.png`). |
| **Bukti (sesudah)** | `SecureSessionVault` menulis lima kunci (`amanah.access_token`, `amanah.refresh_token`, `amanah.issued_at`, `amanah.access_ttl_seconds`, `amanah.refresh_ttl_seconds`) melalui `flutter_secure_storage` 11.2.0 dengan `AndroidOptions(storageNamespace: 'amanah_vault')`. Tidak ada fallback ke SharedPreferences. Web demo memakai `MemorySessionVault` dan label UI jujur "Demo memori sesi (web)". |
| **Dampak** | Tinggi - pengambilalihan sesi dan akses data pengguna. |
| **Kemungkinan** | Sedang - butuh akses perangkat/aplikasi lain atau backup yang bocor. |
| **Severity** | **Tinggi** |
| **Mitigasi** | Secure storage OS, namespace terisolasi, verifikasi baca ulang setelah simpan/rotasi, hapus semua kunci saat logout, token disamarkan (4 karakter terakhir) sebelum ke UI, tidak ada `print`/`debugPrint` token. |
| **Verifikasi** | `test/session_vault_test.dart` (tulis/baca/hapus lima kunci, data tidak lengkap/timestamp rusak -> `null`), `test/session_controller_test.dart` (simpan, rotasi, logout, error aman, audit 12 entri), `test/session_tokens_test.dart` (masking), `security-probe.txt` H-08. |
| **Status** | **Diperbaiki di kode dan test; verifikasi dinamis perangkat tertunda** (tidak ada perangkat/emulator - lihat R-01 di risk register). |

### SEC-002 - Log mentah membocorkan token dan data pribadi

| Field | Isi |
| --- | --- |
| **Temuan** | Log debug yang mencatat header `Authorization`, signed URL, payload password/API key, email, NIK, nomor telepon, dan ID heksadesimal dapat bocor ke logcat, crash report, screenshot, atau saat berbagi log. |
| **Bukti (sebelum)** | Contoh log sintetis mentah di panel Log Aman (screenshot `09-log-mentah.png`) memuat `Bearer DEMO_ACCESS_TOKEN_SINTETIS`, `?token=DEMO_SIGNATURE`, `email=mahasiswa@example.test`, `nik=0000000000000000`, `phone=0800-0000-0000`, `"password":"DEMO_PASSWORD"`, `"api_key":"DEMO_API_KEY"`, dan ID hex 32 karakter. Nilai-nilai tersebut adalah placeholder sintetis, bukan kredensial nyata. |
| **Bukti (sesudah)** | `LogRedactor` memiliki 9 pola dan `redactWithCount` idempoten; `SafeLog` meredaksi sebelum menyimpan ke buffer dan hanya menulis log sistem (`dart:developer`) saat `kDebugMode`. Contoh log menghasilkan tepat **9 penyamaran** (`[EMAIL]`, `[BEARER]`, `[REDACTED]` untuk parameter URL, `[NIK]`, `[PHONE]`, `[REDACTED]` untuk password/api_key, `[HEX_ID]`). Panel hasil di screenshot `10-log-redaksi.png`; host `api.example.test` tetap dipertahankan karena bukan rahasia. |
| **Dampak** | Tinggi - kebocoran token/PII melalui saluran yang sering dianggap sepele. |
| **Kemungkinan** | Tinggi - log debug rutin memuat header dan payload. |
| **Severity** | **Tinggi** |
| **Mitigasi** | Lapisan redaksi berlapis (9 aturan, urutan dari private key/JWT/auth hingga assignment), `SafeLog` sebagai satu-satunya jalur log, 0 `print`/`debugPrint` di `lib/`, log sistem hanya `kDebugMode`, token tidak pernah ditulis utuh ke UI. |
| **Verifikasi** | `test/log_redactor_test.dart` (11 test: tiap kategori, teks biasa, hitungan 9, idempoten, private key multi-baris), `test/safe_log_test.dart` (4 test), `test/log_console_controller_test.dart` (4 test), `test/widget_test.dart` (alur muat mentah -> redaksi -> bersihkan), `security-probe.txt` H-09/H-10, screenshot `09`/`10`. |
| **Status** | **Diperbaiki**. Risiko sisa: regex dapat melewatkan rahasia berpola tidak dikenal atau terpecah antar-baris (R-06). |

### SEC-003 - Manifest dan backup Android membuka data aplikasi

| Field | Isi |
| --- | --- |
| **Temuan** | Manifest bawaan Flutter tidak mematikan backup; Android 12+ juga mengatur ekstraksi data via `dataExtractionRules`. Tanpa `usesCleartextTraffic=false` dan network security config, HTTP polos dan CA pengguna dapat diterima. |
| **Bukti (sebelum)** | Scaffold Flutter tidak mengatur `allowBackup`, `fullBackupContent`, `dataExtractionRules`, `usesCleartextTraffic`, maupun `networkSecurityConfig`. |
| **Bukti (sesudah)** | `AndroidManifest.xml` memuat `android:allowBackup="false"`, `android:fullBackupContent="false"`, `android:dataExtractionRules="@xml/data_extraction_rules"`, `android:usesCleartextTraffic="false"`, `android:networkSecurityConfig="@xml/network_security_config"`. `data_extraction_rules.xml` mengecualikan `root`, `file`, `database`, `sharedpref`, `external` untuk `cloud-backup` dan `device-transfer`. `network_security_config.xml` menolak cleartext dan hanya mempercayai `system` CA tanpa `debug-overrides`. Atribut dan resource ini juga terbukti ada di APK release hasil merge (`artifacts.txt`). |
| **Dampak** | Tinggi - backup/transfer menyalin token dan catatan; MITM pada HTTP polos. |
| **Kemungkinan** | Sedang - backup cloud aktif secara bawaan pada banyak perangkat; serangan MITM butuh posisi jaringan. |
| **Severity** | **Tinggi** |
| **Mitigasi** | Atribut manifest, dua berkas XML kebijakan, verifikasi hasil merge lewat `aapt dump xmltree` pada APK, ditambah validasi `AppConfig` (HTTPS wajib, userinfo/query/fragmen ditolak). |
| **Verifikasi** | `test/app_config_test.dart` (8 test), `security-probe.txt` H-01 s.d. H-05 dan H-11, `artifacts.txt` (atribut manifest + isi resource XML di APK), `manifest-tree.txt`. |
| **Status** | **Diperbaiki**. Catatan: atribut `android:debuggable` tidak dideklarasikan di manifest utama/release; Android hanya mengaktifkannya pada build debug. |

### SEC-004 - Risiko rahasia tertanam di kode atau riwayat Git

| Field | Isi |
| --- | --- |
| **Temuan** | API key, keystore, `key.properties`, `google-services.json`, `.env`, atau firebase options dapat tidak sengaja ter-commit dan terbaca dari binary/riwayat Git. `--dart-define` juga bukan tempat aman untuk rahasia. |
| **Bukti (sebelum)** | Tidak ada mekanisme pemindai rahasia, tidak ada `.gitignore` yang menutup keystore/cloud config/simbol, dan belum ada pemisahan konfigurasi non-rahasia. |
| **Bukti (sesudah)** | `AppConfig.fromEnvironment()` hanya membaca `API_BASE_URL` dan `APP_ENV` (bukan rahasia), memvalidasi HTTPS/host/userinfo/query/fragmen. `SecretGuard` memindai 6 pola rahasia + nama/ekstensi berkas terlarang dengan pengecualian nilai sintetis berpenanda. `.gitignore` menutup `*.jks`, `*.keystore`, `*.p12`, `key.properties`, `.env`, `google-services.json`, `GoogleService-Info.plist`, `firebase_options.dart`, `build/symbols/`, `node_modules/`. Studi kasus teks di tab Hardening menegaskan `--dart-define` dapat diekstrak dan rahasia yang ter-commit harus dirotasi. |
| **Dampak** | Tinggi - akses tidak sah ke layanan pihak ketiga atau signing. |
| **Kemungkinan** | Sedang - kesalahan umum saat pengembangan. |
| **Severity** | **Tinggi** |
| **Mitigasi** | Pemisahan konfigurasi/rahasia, pemindai rahasia dijalankan lokal dan di job CI `verify-week15`, `.gitignore` diperketat, tidak ada kredensial/berkas terlarang di repo, keputusan menerima risiko kecil untuk false positive/negative pemindai (R-09). |
| **Verifikasi** | `test/secret_guard_test.dart` (5 test), `test/app_config_test.dart` (8 test), `secrets.txt` (0 temuan; 0 berkas terlarang), `security-probe.txt` H-11 s.d. H-14, `workflow-yaml.txt`. |
| **Status** | **Diperbaiki**. Tidak ada rahasia nyata di repo/dokumen/screenshot. |

### SEC-005 - Layar sensitif dapat di-screenshot/direkam

| Field | Isi |
| --- | --- |
| **Temuan** | Tab Sesi menampilkan informasi sesi; tanpa `FLAG_SECURE`, isi layar muncul di recents, screenshot, atau screen recording. |
| **Bukti (sebelum)** | Tidak ada pemanggilan `FLAG_SECURE` di `MainActivity.kt` dan tidak ada channel proteksi layar di Dart. |
| **Bukti (sesudah)** | `MainActivity.kt` menerima `enableSecureScreen`/`disableSecureScreen` pada channel `id.polinema.jti.amanah/security` dan memanggil `window.addFlags/clearFlags(FLAG_SECURE)`. `AndroidScreenGuard` memilih channel yang sama; `HomeShell` mengaktifkan saat masuk tab Sesi dan melepas saat keluar atau `dispose`. Di web/non-Android, `NoopScreenGuard` jujur berlabel "Tidak berlaku di web" dan chip `AKTIF` tidak pernah diklaim. |
| **Dampak** | Sedang - kebocoran visual terbatas pada perangkat. |
| **Kemungkinan** | Sedang - screenshot/recents adalah perilaku umum. |
| **Severity** | **Sedang** |
| **Mitigasi** | Channel native + pemanggilan lifecycle tab, toleran terhadap `MissingPluginException`/`PlatformException` agar tidak crash, label jujur per platform. |
| **Verifikasi** | `test/screen_guard_test.dart` (8 test: nama channel, metode native, exception, platform), `test/widget_test.dart` (guard aktif saat tab Sesi, nonaktif saat pindah/dispose, guard palsu web tidak diklaim aktif), `security-probe.txt` H-06/H-07, `artifacts.txt` (MainActivity ada di APK). |
| **Status** | **Diperbaiki sebagian - terverifikasi statis dan unit/widget; uji dinamis perangkat tertunda** (R-01, R-07). |

### SEC-006 - Artefak rilis tanpa obfuscation dan simbol debug

| Field | Isi |
| --- | --- |
| **Temuan** | Build release tanpa `--obfuscate`/`--split-debug-info` menyisakan nama simbol yang memudahkan reverse engineering. |
| **Bukti (sebelum)** | Belum ada perintah build rilis terobfuskasi maupun pemisahan simbol di proyek. |
| **Bukti (sesudah)** | APK dibangun dengan `flutter build apk --release --obfuscate --split-debug-info=build/symbols`. Tiga berkas simbol (`app.android-arm.symbols`, `app.android-arm64.symbols`, `app.android-x64.symbols`) berada di `build/symbols/` yang di-ignore, tidak ada `.symbols` di APK, dan tidak ada `kernel_blob.bin` di APK. |
| **Dampak** | Sedang - mempermudah analisis klien (obfuscation bukan enkripsi). |
| **Kemungkinan** | Sedang - APK selalu dapat dibongkar. |
| **Severity** | **Sedang** |
| **Mitigasi** | Obfuscation Dart, split symbols, R8/ProGuard untuk kode Java/Kotlin, instruksi simbolisasi `flutter symbolize` di `symbols.txt`, dan kesadaran bahwa kontrol keamanan tidak bergantung pada obfuscation. |
| **Verifikasi** | `apk-build.txt`, `artifacts.txt` (audit isi arsip APK: 0 `kernel_blob.bin`, 0 `.symbols`, 0 entri terlarang), `symbols.txt`, `security-probe.txt` H-14. |
| **Status** | **Diperbaiki**. Catatan jujur: peringatan build tentang DWARF pada pustaka native engine Flutter tetap muncul; simbol Dart aplikasi sudah terpisah (R-08). |

### SEC-007 - Izin dan komponen exported berlebih

| Field | Isi |
| --- | --- |
| **Temuan** | Izin berlebih atau komponen exported tanpa perlindungan memperluas permukaan serangan. |
| **Bukti (sebelum)** | Scaffold Flutter belum ditinjau; belum ada probe statis yang mengunci daftar izin/komponen. |
| **Bukti (sesudah)** | APK hanya meminta `android.permission.INTERNET` (dan permission internal `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` dari AndroidX). Satu-satunya komponen exported adalah `MainActivity` (launcher, memang wajib). `androidx.profileinstaller.ProfileInstallReceiver` exported tetapi dilindungi permission `android.permission.DUMP` milik sistem. |
| **Dampak** | Rendah/Sedang - tergantung izin yang diminta. |
| **Kemungkinan** | Rendah pada daftar saat ini. |
| **Severity** | **Rendah** |
| **Mitigasi** | Tidak menambah izin tanpa kebutuhan fitur, review manifest hasil merge lewat `aapt`, probe H-05 mengunci jumlah `uses-permission`. |
| **Verifikasi** | `security-probe.txt` H-05, `artifacts.txt` (permission, exported, receiver), `manifest-tree.txt`. |
| **Status** | **Diterima/dipantau** - receiver AndroidX berasal dari dependensi resmi dan dilindungi permission sistem (R-11). |

### SEC-008 - Otorisasi server dan IDOR tidak dapat diuji di demo

| Field | Isi |
| --- | --- |
| **Temuan** | Aplikasi demo tidak memiliki backend. Pemeriksaan akses hanya di klien dan token hanya sintetis. Pada aplikasi nyata, pengecekan otorisasi per objek wajib di server; menyembunyikan tombol atau ID yang sulit ditebak bukan kontrol keamanan. |
| **Bukti** | Tidak ada endpoint nyata; `AppConfig` memakai `https://api.example.test`; sesi dibuat dan dirotasi secara lokal dengan penanda `DEMO_`. Hardening tab secara eksplisit menyatakan "Tidak ada backend nyata; otorisasi server dan IDOR tidak dapat diuji di sini." |
| **Dampak** | Tinggi untuk aplikasi produksi - kebocoran data mahasiswa lain. |
| **Kemungkinan** | Sedang (jika backend dibangun tanpa uji negatif). |
| **Severity** | **Tinggi (risiko diterima untuk demo)** |
| **Mitigasi** | Tidak diklaim selesai. Rekomendasi untuk backend: otorisasi per objek berdasarkan identitas dari token tervalidasi, uji IDOR/BOLA, validasi input server, rate limiting, audit log, revoke refresh token saat logout/ganti perangkat, rotasi refresh token oleh server. |
| **Verifikasi** | Tidak dapat diverifikasi tanpa backend. Yang sudah ada: klien tidak mengklaim otorisasi server, error UI tidak membocorkan detail internal, dan `AppConfig` mewajibkan HTTPS. |
| **Status** | **Diterima sebagai keterbatasan/risiko sisa** (R-02). |

### SEC-009 - Certificate pinning belum diterapkan

| Field | Isi |
| --- | --- |
| **Temuan** | Pinning CA/sertifikat dapat mempersempit MITM, tetapi tidak diterapkan karena domain `api.example.test` bukan milik pengembang dan belum ada sertifikat/rencana rotasi nyata. Pinning tanpa rencana rotasi justru dapat memutus semua pengguna saat sertifikat berganti. |
| **Bukti** | Tidak ada berkas CA/sertifikat di aset; tidak ada dependensi Dio/HTTP client yang memakai pinning; hard tab menyatakan "Certificate pinning tidak diterapkan karena domain contoh bukan milik pengembang." |
| **Dampak** | Sedang - MITM dengan CA yang dipercaya sistem (misalnya perangkat yang dikompromikan) tidak terdeteksi. |
| **Kemungkinan** | Rendah pada demo tanpa data nyata. |
| **Severity** | **Sedang** |
| **Mitigasi** | TLS bawaan + cleartext ditolak + hanya CA sistem; rencana pinning didokumentasikan di risk register (R-03) untuk diterapkan saat domain dan sertifikat nyata tersedia, dengan backup pin dan rencana rotasi. |
| **Verifikasi** | `security-probe.txt` H-03/H-04; tidak ada klaim pinning aktif di UI/dokumen. |
| **Status** | **Diterima sebagai risiko sisa** (R-03). |

### SEC-010 - APK release ditandatangani debug key lokal

| Field | Isi |
| --- | --- |
| **Temuan** | Build release praktikum memakai debug keystore scaffold (`CN=Android Debug`). Kunci debug dapat diketahui publik; APK tidak boleh diunggah ke Play Store atau didistribusikan sebagai rilis produksi. |
| **Bukti** | `apksigner verify --verbose --print-certs` melaporkan `Number of signers: 1`, `Signer #1 certificate DN: C=US, O=Android, CN=Android Debug`, hanya skema v2 aktif. Tidak ada `key.properties`/keystore di repo (`.gitignore` + `secrets.txt`). |
| **Dampak** | Tinggi jika didistribusikan - pembaruan tidak dapat dipercaya dan signing identity bukan milik pengembang. |
| **Kemungkinan** | Pasti terjadi bila APK diunggah apa adanya. |
| **Severity** | **Tinggi untuk distribusi; dapat diterima untuk artefak lokal** |
| **Mitigasi** | Dokumen dan UI menandai APK sebagai bukan artefak siap unggah; `key.properties`, `*.jks`, `*.keystore` di-ignore; prosedur produksi harus memakai upload key di CI secret/Play App Signing, bukan repo. |
| **Verifikasi** | `signing.txt`, `artifacts.txt`, `secrets.txt`, `security-probe.txt` H-12/H-13. |
| **Status** | **Diterima sementara untuk artefak praktikum** (R-04); wajib diganti sebelum distribusi. |

## 4. Tiga perbaikan prioritas tinggi: sebelum vs sesudah

Ringkasan ini memenuhi syarat minimal tiga perbaikan nyata dengan bukti dan
cara verifikasi. Semua angka dapat direproduksi dengan perintah di bagian 5.

| # | Perbaikan | Sebelum (baseline) | Sesudah (terpasang) | Bukti utama | Cara verifikasi |
| --- | --- | --- | --- | --- | --- |
| 1 | **Secure storage sesi** (SEC-001) | Sesi demo di memori proses/scaffold tanpa enkripsi OS; label tidak membedakan backend; tidak ada penguncian kunci. | `SecureSessionVault` + `flutter_secure_storage` 11.2.0 (`storageNamespace: 'amanah_vault'`), lima kunci `amanah.*`, baca ulang setelah simpan/rotasi, logout menghapus semua, web jujur memakai memori. | `test/session_vault_test.dart`, `test/session_controller_test.dart`, `security-probe.txt` H-08, screenshot `04`-`07`. | `flutter test test/session_vault_test.dart test/session_controller_test.dart`; `dart run tool/security_probe.dart` (H-08); untuk perangkat: `adb shell run-as id.polinema.jti.week15_secure_mobile ls shared_prefs` harus tidak memuat token. |
| 2 | **Redaksi log + log aman** (SEC-002) | Log mentah memuat Bearer token, signed URL, email, NIK, nomor telepon, password, API key, dan ID hex. | `LogRedactor` 9 aturan, idempoten; `SafeLog` meredaksi sebelum menyimpan, log sistem hanya `kDebugMode`; 0 `print`/`debugPrint`; contoh log menghasilkan 9 penyamaran. | `test/log_redactor_test.dart`, `test/safe_log_test.dart`, `test/widget_test.dart`, `security-probe.txt` H-09/H-10, screenshot `09-log-mentah.png` vs `10-log-redaksi.png`. | `flutter test test/log_redactor_test.dart test/safe_log_test.dart`; `dart run tool/security_probe.dart` (H-09/H-10); bandingkan kedua screenshot. |
| 3 | **Hardening manifest, backup, dan jaringan** (SEC-003) | Atribut backup/cleartext/network config tidak diatur (bawaan scaffold). | `allowBackup=false`, `fullBackupContent=false`, `dataExtractionRules`, `usesCleartextTraffic=false`, `networkSecurityConfig` hanya CA sistem; `AppConfig` wajib HTTPS dan menolak userinfo/query/fragmen. | `security-probe.txt` H-01 s.d. H-04, H-11; `artifacts.txt`; `manifest-tree.txt`; `test/app_config_test.dart`. | `dart run tool/security_probe.dart`; `aapt dump xmltree build/app/outputs/flutter-apk/app-release.apk AndroidManifest.xml`; buka `res/*.xml` di APK seperti di `artifacts.txt`. |

Perbaikan pendukung (bukan prioritas tinggi, tetapi nyata): `FLAG_SECURE`
pada tab Sesi (SEC-005), obfuscation + split symbols (SEC-006),
pemindai rahasia + `.gitignore` (SEC-004), dan minimalisasi izin (SEC-007).

## 5. Cara reproduksi verifikasi

Jalankan dari folder `15-week-15-secure-mobile-development/`:

```powershell
flutter pub get
dart format --output=none --set-exit-if-changed lib test tool
flutter analyze --fatal-infos
flutter test --coverage --reporter expanded
dart run tool/check_secrets.dart
dart run tool/security_probe.dart
flutter build web --release --no-wasm-dry-run
flutter build apk --release --obfuscate --split-debug-info=build/symbols
powershell -ExecutionPolicy Bypass -File tool/collect_evidence.ps1 -SkipBuilds
```

`collect_evidence.ps1` (tanpa `-SkipBuilds` untuk menghitung ulang build)
menulis seluruh berkas di `docs/verification/` sebagai UTF-8 tanpa BOM.
Screenshot web diambil satu per satu dengan satu proses Chrome per gambar:

```powershell
node tool/serve_web.js build/web 8133   # terminal terpisah
node tool/screenshot_web.js screenshots/01-beranda.png beranda
node tool/render_terminal.js docs/verification/test.txt screenshots/terminal-test.png
```

Hentikan server setelah selesai dan pastikan port 8133 tidak lagi listen.
Bukti APK diambil dari `build/app/outputs/flutter-apk/app-release.apk`
dengan `aapt` dan `apksigner` dari Android SDK build-tools 36.0.0.

## 6. Keterbatasan dan pengujian yang belum dapat dijalankan

1. **Tidak ada perangkat/emulator** - `adb devices` kosong dan
   `emulator -list-avds` kosong (`device-check.txt`). Akibatnya belum ada
   bukti dinamis untuk: isi Keystore/SharedPreferences lewat `run-as`,
   `FLAG_SECURE` pada recents/screenshot nyata, instalasi APK, dan alur
   simpan/rotasi/logout di perangkat. Pengganti yang benar-benar dijalankan:
   unit/widget test dengan mock channel dan mock storage, analisis APK
   release, serta probe statis.
2. **Tidak ada backend nyata** - otorisasi server, IDOR/BOLA, rate limit,
   dan pencabutan token tidak dapat diuji (SEC-008).
3. **Tidak ada certificate pinning** - domain contoh bukan milik pengembang;
   hanya TLS bawaan + CA sistem yang dikonfigurasi (SEC-009).
4. **Signing debug** - APK bukan artefak siap unggah (SEC-010).
5. **Web demo** - `MemorySessionVault` hanya menyimpan sesi di memori tab;
   screenshot web tidak membuktikan enkripsi Keystore dan tidak boleh
   ditafsirkan demikian. Label di UI menyatakan hal ini.
6. **CI belum dijalankan di GitHub Actions** - job `verify-week15` sudah
   ditambahkan ke `.github/workflows/ci.yml` dan cuplikannya direkam di
   `workflow-yaml.txt`; eksekusi nyata di runner GitHub belum diverifikasi.
7. **MobSF tidak dijalankan** - tidak terpasang di lingkungan ini; analisis
   APK dilakukan dengan `aapt`, `apksigner`, dan audit arsip ZIP.

Rencana verifikasi perangkat saat tersedia: (a) build debug lalu
`adb shell run-as id.polinema.jti.week15_secure_mobile ls shared_prefs` dan
`cat shared_prefs/FlutterSharedPreferences.xml` untuk memastikan tidak ada
token; (b) simpan sesi, tekan Home, periksa recents tidak menampilkan isi
tab Sesi dan screenshot diblokir; (c) `adb shell dumpsys window | grep
FLAG_SECURE` atau inspeksi flag jendela saat tab Sesi aktif; (d) uji
rotasi/logout lalu baca ulang storage; (e) pasang APK release dan ulangi
alur utama; (f) uji jaringan dengan proxy MITM untuk memastikan HTTP
ditolak. Semua pengujian hanya pada perangkat/aplikasi sendiri dengan data
sintetis.

## 7. Kesimpulan review

Tiga risiko tinggi utama (penyimpanan token, kebocoran log, konfigurasi
backup/jaringan) sudah ditutup dengan kontrol nyata, test, dan bukti yang
dapat direproduksi. Sisa risiko utama bersifat struktural dan diakui
terbuka: tidak ada backend untuk otorisasi server, tidak ada perangkat untuk
bukti dinamis, pinning belum diterapkan, dan APK masih memakai debug key.
Keputusan: **layak untuk demo praktikum dan portofolio dengan batasan yang
dinyatakan; belum layak untuk distribusi produksi.** Rincian keputusan ada
di [`risk-register.md`](risk-register.md).
