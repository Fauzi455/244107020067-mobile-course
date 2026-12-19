# Release Report - Beta Pulse (Week 14)

Dokumen ini merangkum kesiapan kandidat beta **Beta Pulse** (`week14_deployment`)
untuk Week 14: Deployment & Monitoring. Seluruh angka di bawah berasal dari
keluaran perintah nyata di mesin ini dan tersimpan di `docs/verification/`.
Tidak ada dashboard Firebase, Play Console, atau distribusi tester yang
diklaim telah dijalankan bila layanan tersebut tidak tersedia.

## 1. Identitas kandidat

| Item | Nilai |
| --- | --- |
| Aplikasi | Beta Pulse (`week14_deployment`) |
| Konsep | Pusat kendali kandidat beta: preflight, telemetri lokal, triage |
| Versi aplikasi | `1.2.0` (semantic versioning) |
| Build number | `5` |
| Label versi | `1.2.0+5` |
| Tag kandidat | `v1.2.0-beta.1` |
| Application ID | `id.polinema.jti.week14_deployment` |
| Label Android | `Beta Pulse` |
| Branch kerja | `docs/week8-review` |
| Commit HEAD saat verifikasi | `6ea5aaa feat(week12): papan tugas dengan 56 unit/widget test dan dokumentasi QA` |
| Status commit Week 14 | Belum di-commit dan belum di-push (menunggu kepastian pemilik repo) |

Catatan versi: kandidat ini memakai `1.2.0+5`, bukan `1.2.0+3` seperti contoh
referensi. Untuk unggahan ulang tanpa mengubah versi aplikasi, build number
naik menjadi `1.2.0+6`; untuk perbaikan patch, gunakan `1.2.1+6`. Aturan ini
juga ditampilkan di tab Kandidat.

## 2. Tugas 1 - Kandidat beta dan preflight

### Pemeriksaan lokal

| Pemeriksaan | Perintah | Hasil | Bukti |
| --- | --- | --- | --- |
| Format | `dart format --output=none --set-exit-if-changed .` | 28 berkas, 0 berubah, exit 0 | `docs/verification/format.txt` |
| Analisis statis | `flutter analyze --fatal-infos` | No issues found, exit 0 | `docs/verification/analyze.txt` |
| Unit dan widget test | `flutter test --coverage --reporter expanded` | 76 pengujian lulus, exit 0 | `docs/verification/test.txt` |
| Coverage | dihitung dari `coverage/lcov.info` | 775/803 baris = 96.51% | `docs/verification/coverage.txt` |
| Pemeriksaan rahasia | `dart run tool/check_secrets.dart` | 0 temuan | `docs/verification/secrets.txt` |
| Build web | `flutter build web --release` | `build/web` terbentuk | `docs/verification/web-build.txt` |
| Build APK | `flutter build apk --release` | 45.912.536 byte (43.79 MB) | `docs/verification/apk-build.txt` |
| Build AAB | `flutter build appbundle --release` | 47.607.087 byte (45.40 MB) | `docs/verification/aab-build.txt` |

Rincian artefak ada di `docs/verification/artifacts.txt`:

- APK `build/app/outputs/flutter-apk/app-release.apk`
  - Ukuran: 45.912.536 byte (43.79 MB)
  - SHA-256: `54CB1E3329F1AF90708CED63C8533C9B7D394A6023EA16B813344953D05649F9`
- AAB `build/app/outputs/bundle/release/app-release.aab`
  - Ukuran: 47.607.087 byte (45.40 MB)
  - SHA-256: `26773C51F1A13EA30F2453E2E781AF3233ABAC89E944063FF7D89152642447D6`
- `aapt dump badging` APK: `versionCode='5'`, `versionName='1.2.0'`,
  label `Beta Pulse`, `sdkVersion:'24'`, `targetSdkVersion:'36'`.

### Temuan pada artefak dan lingkungan

- APK dan AAB dapat dibangun tanpa `google-services.json` karena plugin Gradle
  `com.google.gms.google-services` tidak dipasang; inisialisasi Firebase
  dilakukan saat runtime dan gagal dengan aman ke mode log lokal.
- `apksigner verify --print-certs --verbose` menunjukkan penandatangan
  `C=US, O=Android, CN=Android Debug` (skema v2). Artinya build ini masih
  memakai debug signing dan **belum layak** diunggah ke Play Store sebagai
  rilis produksi. Bukti: `docs/verification/signing.txt`.
- Lingkungan tidak memiliki `google-services.json`,
  `lib/firebase_options.dart`, `android/key.properties`, Firebase CLI, maupun
  gcloud CLI. Bukti: `docs/verification/environment.txt`.
- Persentase baris terendah ada di `lib/core/firebase_telemetry_gateway.dart`
  (29.4%) karena panggilan Analytics/Crashlytics nyata memerlukan project
  Firebase; jalur kegagalan inisialisasi sudah diuji.

## 3. Tugas 2 - Distribusi beta

### Status: BELUM DILAKSANAKAN (layanan dan perangkat tidak tersedia)

- Play Console Internal testing tidak dapat diakses dari lingkungan ini.
- Firebase App Distribution tidak dapat dihubungkan karena tidak ada project
  Firebase, kredensial, atau Firebase CLI.
- `adb devices` tidak menampilkan perangkat apa pun dan daftar AVD kosong,
  sehingga pemasangan APK serta uji perangkat belum dapat dilakukan.

Tidak ada tautan rilis, tangkapan layar konsol, atau catatan perangkat yang
dibuat-buat untuk menutupi kekurangan ini.

### Demonstrasi alternatif yang benar-benar dijalankan

Kandidat dijalankan sebagai build web release lokal di
`http://127.0.0.1:8132/` dan dioperasikan pada viewport mobile 390x780
(device scale factor 2). Setiap tangkapan layar diambil oleh proses Chrome
terpisah yang langsung ditutup setelah menyimpan gambar. Alur yang terbukti
dari layar:

1. Tab **Kandidat**: label `1.2.0+5`, tag beta, checklist 5/5 preflight,
   daftar perubahan, kartu versioning, dan catatan bukti.
2. Tab **Telemetri**: status `Mode log lokal` dengan badge `LOKAL`; tombol
   `Kirim event beta_feedback_sent` menambah entri EVENT berisi
   `screen_name=beta_feedback_page`; tombol `Catat error non-fatal uji`
   menambah entri NON-FATAL `BetaProbeException`; tombol `Bersihkan`
   mengosongkan log; kartu privasi menampilkan daftar data yang tidak dikirim.
3. Tab **Triage**: keputusan awal `Tahan perluasan beta`, metrik 0/0/0, kartu
   log tersamarkan untuk AI, lembar detail keputusan berisi bukti yang kurang
   dan langkah berikutnya, serta kartu risiko dan keterbatasan.

Daftar gambar ada di `screenshots/` dan ditampilkan di `README.md`.

### Batasan demonstrasi web

- Build web bukan bukti distribusi Android, bukan bukti pemasangan di
  perangkat, dan bukan bukti data diterima backend apa pun.
- Log pada mode lokal hanya disimpan di memori sesi dan hilang saat halaman
  atau aplikasi ditutup.
- Tidak ada beta tester eksternal yang diundang.

### Rencana saat layanan tersedia

1. Daftarkan aplikasi di Play Console atau project Firebase App Distribution.
2. Unggah **AAB bertanda tangan produksi** (bukan artefak debug signing ini)
   ke track Internal testing; bila hanya menguji ulang build yang sama,
   naikkan dulu build number menjadi `1.2.0+6`.
3. Undang tester internal, pasang lewat tautan undangan atau `adb install`,
   lalu catat model perangkat, versi Android, dan hasil uji di laporan ini.
4. Simpan tangkapan layar konsol dan hash artefak yang benar-benar diunggah.

## 4. Tugas 3 - Crashlytics, Analytics, dan verifikasi dashboard

### Yang sudah terpasang di kode

- Dependensi: `firebase_core`, `firebase_analytics`, `firebase_crashlytics`.
- `lib/core/firebase_telemetry_gateway.dart`:
  - `Firebase.initializeApp()` dibungkus `try/catch`; bila gagal,
    `initialize()` mengembalikan `false`.
  - Handler global: `FlutterError.onError =
    FirebaseCrashlytics.instance.recordFlutterFatalError` dan
    `PlatformDispatcher.instance.onError` memanggil
    `recordError(..., fatal: true)`.
  - Event dikirim lewat `FirebaseAnalytics.instance.logEvent`.
- `lib/domain/telemetry_controller.dart`:
  - Event non-sensitif bernama `beta_feedback_sent` dengan satu parameter
    `screen_name` (nilai bawaan `beta_feedback_page`).
  - Tombol error uji mengirim non-fatal `BetaProbeException` dengan alasan
    `beta_probe_non_fatal`.
  - Bila inisialisasi atau pengiriman gagal, mode turun ke `localOnly` dan
    catatan tetap tersimpan di log lokal; aplikasi tidak crash.
  - Handler error lokal dipasang hanya saat mode lokal dan dapat diuji.
- `lib/core/telemetry_sanitizer.dart`:
  - `sanitizeParameters` membuang kunci sensitif (email, token, password,
    authorization, NIK, nomor telepon, catatan, ID pengguna/sesi) dan nilai
    string yang mengandung email atau token.
  - `redactForAi` menyamarkan header Authorization, Bearer token, email,
    pasangan kunci/nilai sensitif, token GitHub/Firebase, dan ID heksadesimal
    panjang sebelum log dibagikan ke AI.

### Status verifikasi dashboard: BELUM DIVERIFIKASI

Di lingkungan ini belum ada project Firebase, `google-services.json`, maupun
`firebase_options.dart`. Akibatnya:

- Crashlytics dan Analytics tidak pernah menerima data nyata dari build ini.
- Tidak ada tangkapan layar dashboard, event count, atau crash report yang
  dapat dilampirkan; klaim apa pun tentang angka dashboard akan tidak benar.
- Perilaku yang **dapat** dibuktikan hanyalah jalur fallback: aplikasi web
  menampilkan `Mode log lokal` / `LOKAL`, entri sistem `monitoring_fallback`,
  event `beta_feedback_sent`, dan non-fatal `BetaProbeException` di memori.
- Unit/widget test memakai gateway palsu untuk membuktikan kontrak kedua mode
  (Firebase sukses, kegagalan inisialisasi, kegagalan pengiriman event/error).

### Rencana verifikasi dashboard saat kredensial tersedia

1. Hubungkan project Firebase melalui `flutterfire configure` (menghasilkan
   konfigurasi platform di luar repositori publik; jangan commit berkas
   rahasia apa pun).
2. Jalankan build di perangkat/emulator, kirim `beta_feedback_sent` dan error
   non-fatal uji, lalu pastikan event dan non-fatal muncul di Firebase
   Analytics DebugView dan Crashlytics dengan versi `1.2.0+5`.
3. Uji crash fatal terkendali pada build debug/internal untuk memastikan
   laporan fatal masuk sebelum memperluas beta (jangan memicu crash pada tester
   eksternal).
4. Simpan tangkapan layar dashboard dan perbarui bagian ini dengan bukti nyata.

## 5. Tugas 4 - Laporan rilis ini

Bagian 1-7 pada dokumen ini adalah laporan rilis yang diminta: identitas
kandidat, bukti yang tersedia, hasil uji, temuan, dampak, keputusan, dan
langkah berikutnya. Semua berkas bukti memakai jalur relatif terhadap folder
`14-week-14-deployment-monitoring/`.

## 6. Tugas 5 - Catatan penggunaan AI

Analisis log dengan AI, contoh log yang sudah disamarkan, batas penggunaan,
dan catatan keputusan manusia atas keluaran AI ada di
[`docs/ai-log-analysis.md`](ai-log-analysis.md).

## 7. Temuan, dampak, keputusan, dan langkah berikutnya

### Temuan

| Kode | Temuan | Bukti |
| --- | --- | --- |
| F1 | Semua pemeriksaan kualitas lokal lulus: format, analyze, 76 test, coverage 96.51%, 0 temuan rahasia | `format.txt`, `analyze.txt`, `test.txt`, `coverage.txt`, `secrets.txt` |
| F2 | Sumber daya Firebase (project, konfigurasi, CLI) tidak tersedia; runtime selalu memakai log lokal | `environment.txt`, screenshot `04-telemetri-awal.png` |
| F3 | Tidak ada perangkat atau emulator terhubung sehingga distribusi/uji perangkat belum berjalan | `environment.txt` |
| F4 | Artefak APK/AAB valid dibangun tetapi memakai debug signing | `artifacts.txt`, `signing.txt` |
| F5 | Event `beta_feedback_sent` dan error non-fatal hanya tercatat di memori sesi lokal; belum ada data yang keluar ke dashboard | screenshot `05-telemetri-event.png`, `06-telemetri-nonfatal.png` |
| F6 | Dashboard Firebase belum terverifikasi sehingga keputusan triage otomatis menahan perluasan beta | `08-triage-tahan.png`, `09-triage-detail.png` |

### Dampak

- Kandidat cukup untuk demonstrasi lokal dan pengujian otomatis, tetapi belum
  memenuhi bukti minimum untuk memperluas beta ke tester eksternal.
- Penguji belum dapat memasang aplikasi di perangkat nyata dari repositori ini
  karena belum ada jalur distribusi maupun signing produksi.
- Tidak ada data pengguna yang dikirim ke layanan eksternal; risiko privasi
  dari build ini rendah, tetapi telemetri produksi juga belum terbukti bekerja.

### Keputusan

**Tahan perluasan beta (hold)** untuk kandidat `1.2.0+5`.
Kebijakan `TriagePolicy` di aplikasi menilai tiga penghalang belum terpenuhi:
dashboard Firebase belum terverifikasi, signing produksi belum siap, dan umpan
balik tester eksternal belum terkumpul. Dengan 0 crash fatal di log lokal,
status tetap `hold`; bila satu saja crash fatal tercatat, status berubah
menjadi `stopAndFix` sesuai kebijakan yang diuji. Kandidat boleh dipakai untuk
demo lokal dan pengujian internal di mesin pengembang.

### Langkah berikutnya

1. Siapkan project Firebase dan konfigurasi platform, lalu verifikasi event
   `beta_feedback_sent` serta error non-fatal di dashboard sebelum mengubah
   status menjadi lanjut beta.
2. Buat keystore produksi dan simpan kredensialnya hanya di GitHub Actions
   Secrets atau penyimpanan rahasia; jangan pernah masuk repositori.
3. Bangun ulang AAB bertanda tangan produksi dengan build number baru
   (`1.2.0+6` bila isi aplikasi sama) dan ulangi preflight.
4. Distribusikan ke Internal testing/Firebase App Distribution, uji di minimal
   satu perangkat nyata, lalu catat model perangkat dan temuan.
5. Perbarui `docs/release-report.md` dengan bukti dashboard dan distribusi
   yang benar-benar terjadi, lalu putuskan kelanjutan beta.

## 8. Cara mereproduksi bukti lokal

```powershell
cd 14-week-14-deployment-monitoring
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test --coverage
dart run tool/check_secrets.dart
flutter build web --release
flutter build apk --release
flutter build appbundle --release
```

Untuk demo web dan tangkapan layar, jalankan server `node tool/serve_web.js
build/web 8132`, lalu satu perintah `node tool/screenshot_web.js <output.png>
<step>` untuk setiap gambar; hentikan server setelah selesai. Workflow CI
terdapat di `.github/workflows/flutter-ci.yml` (standalone Week 14) dan job
`verify-week14` di `.github/workflows/ci.yml` root; validasi sintaks YAML
tercatat di `docs/verification/workflow-yaml.txt`. Workflow tersebut belum
dijalankan di GitHub Actions dari lingkungan ini.
