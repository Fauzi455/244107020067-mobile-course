# Catatan Penggunaan AI - Week 14

Dokumen ini mencatat bagaimana AI dipakai selama mengerjakan Week 14,
konteks log yang boleh dibagikan, cara penyamaran data, dan batas keputusan
manusia. Semua contoh log di bawah bersifat fiktif dan sudah disamarkan.

## 1. Peran AI dalam pengerjaan

AI (asisten pengkodean dalam sesi ini) membantu untuk:

- menyusun kerangka aplikasi Flutter **Beta Pulse** dan memecah logika menjadi
  `core`, `domain`, `data`, dan `presentation`;
- menulis unit test, widget test, serta test aturan pemeriksaan rahasia;
- menulis tooling lokal (`tool/serve_web.js`, `tool/screenshot_web.js`,
  `tool/render_terminal.js`, `tool/check_secrets.dart`);
- menyiapkan draf workflow CI dan dokumen laporan.

AI **tidak** memiliki akses ke Firebase Console, Play Console, perangkat uji,
maupun kredensial apa pun. AI juga tidak diberi wewenang untuk memutuskan
rilis: keputusan akhir tetap diambil manusia berdasarkan bukti di
`docs/verification/`.

## 2. Apa yang tidak pernah dibagikan ke AI

Hal-hal berikut tidak pernah dimasukkan ke prompt, berkas bukti, atau repositori:

- isi keystore, password keystore, alias/key password, dan `key.properties`;
- isi `google-services.json`, service account JSON, atau token akses apa pun;
- token GitHub, token API, cookie sesi, atau header Authorization nyata;
- email, NIK, nomor HP, nama, atau isi catatan pengguna/tester nyata;
- ID perangkat/instalasi nyata dan ID sesi nyata.

Tool `tool/check_secrets.dart` dengan aturan `lib/core/secret_sentinel.dart`
dijalankan untuk memastikan tidak ada nama berkas rahasia atau pola
kredensial yang tertinggal di repositori kandidat. Hasil akhirnya: 0 temuan
(`docs/verification/secrets.txt`).

## 3. Konteks log yang disamarkan

Sebelum log atau pesan galat dibagikan ke AI, terapkan
`TelemetrySanitizer.redactForAi`. Aturan penyamaran mencakup:

- header `Authorization` dan token `Bearer`;
- alamat email;
- pasangan kunci/nilai untuk `password`, `token`, `secret`, `api_key`,
  `installation_id`, `session_id`, `user_id`, dan `device_id`;
- token bergaya GitHub/Firebase dan ID heksadesimal panjang.

### Contoh 1 - log event dan error non-fatal (fiktif)

Log mentah yang disiapkan pengembang (tidak pernah berisi data nyata):

```text
beta_feedback_sent
  screen_name=beta_feedback_page
  app=1.2.0+5
  email: tester@example.com
  Authorization: Bearer abc.def.ghi
BetaProbeException: Uji error non-fatal Week 14
  app=1.2.0+5
  password=nilairhs
  installation_id: 0123456789abcdef0123456789abcdef
```

Konteks yang benar-benar ditempel ke prompt AI setelah disamarkan:

```text
beta_feedback_sent
  screen_name=beta_feedback_page
  app=1.2.0+5
  email: [EMAIL]
  Authorization=[REDACTED]
BetaProbeException: Uji error non-fatal Week 14
  app=1.2.0+5
  password=[REDACTED]
  installation_id: [HEX_ID]
```

### Contoh 2 - pesan kegagalan inisialisasi

Log mentah (fiktif):

```text
Firebase.initializeApp gagal untuk project demo-beta-pulse
  client_email: bot@demo-beta-pulse.iam.gserviceaccount.com
  private_key: <tidak pernah ditempel ke AI>
```

Konteks yang dibagikan ke AI:

```text
Firebase.initializeApp gagal untuk project [PROJECT_ID]
  client_email: [EMAIL]
  private_key: [PRIVATE_KEY] (tidak disertakan)
```

### Contoh 3 - log build artefak

Yang dibagikan hanya ringkasan non-sensitif:

```text
flutter build appbundle --release
versionName=1.2.0 versionCode=5
ukuran=47.607.087 byte
sha256=26773C51F1A13EA30F2453E2E781AF3233ABAC89E944063FF7D89152642447D6
```

SHA-256 artefak bukan rahasia; nilai itu diambil langsung dari
`docs/verification/artifacts.txt`, bukan dikarang oleh AI.

## 4. Contoh prompt yang dipakai

Contoh prompt ringkas (tanpa data pribadi):

```text
Konteks: Flutter 3.50.1, Dart 3.14.0, target Android + web.
Versi kandidat 1.2.0+5. Firebase belum terkonfigurasi sehingga aplikasi
memakai fallback log lokal. Saya butuh:
1) halaman pengaturan event beta_feedback_sent dengan parameter screen_name;
2) sanitasi parameter sensitif;
3) kebijakan triage hold / continueBeta / stopAndFix;
4) test unit dan widget untuk semua cabang.
Batasan: jangan mengklaim dashboard Firebase atau distribusi sudah berjalan.
```

Contoh prompt analisis log (memakai log tersamarkan dari Contoh 1):

```text
Berikut log tersamarkan dari build 1.2.0+5. Jelaskan kemungkinan penyebab
BetaProbeException dan langkah verifikasi berikutnya. Jangan menebak data
yang tidak ada di log.
```

## 5. Cara verifikasi keluaran AI

Setiap saran AI diverifikasi ulang dengan perintah nyata sebelum dicatat
sebagai bukti:

1. `dart format --output=none --set-exit-if-changed .` dan
   `flutter analyze --fatal-infos` harus bersih.
2. `flutter test --coverage --reporter expanded` harus lulus; jumlah dan nama
   test diambil dari keluaran asli.
3. Angka ukuran, SHA-256, badging, dan sertifikat diambil dari keluaran
   `Get-Item`, `Get-FileHash`, `aapt`, dan `apksigner`, bukan dari perkiraan AI.
4. Tangkapan layar diambil dari aplikasi yang benar-benar berjalan, lalu
   diperiksa satu per satu. Contoh koreksi nyata: koordinat tombol
   `Catat error non-fatal uji` sempat meleset; pemeriksaan piksel pada gambar
   menunjukkan pusat tombol ada di y=402 (bukan 422), lalu skrip diperbaiki
   dan tangkapan layar diambil ulang.
5. Bila layanan tidak tersedia, laporan menulis "belum diverifikasi" dan
   menampilkan demonstrasi alternatif, bukan tangkapan layar atau angka
   dashboard palsu.

## 6. Keputusan manusia atas keluaran AI

| Keluaran AI | Keputusan manusia | Alasan |
| --- | --- | --- |
| Draf aturan triage | Diterima setelah test | Tiga status dan cabang alasan diuji; status awal kandidat `hold` |
| Draf sanitasi parameter dan log | Diterima setelah test | Parameter sensitif dan email/token terbukti tersaring di unit test |
| Draf gateway Firebase | Disesuaikan | Inisialisasi dibungkus `try/catch`; kegagalan harus menjadi mode lokal, bukan crash |
| Draf workflow CI | Diterima setelah validasi YAML | Kedua YAML valid via PyYAML; belum dijalankan di GitHub Actions dan tidak diklaim demikian |
| Status distribusi/dashboard | Ditolak untuk diklaim sukses | Tidak ada akses layanan/perangkat; laporan wajib jujur soal keterbatasan |

## 7. Batas dan risiko penggunaan AI

- AI dapat menghasilkan kode atau angka yang tampak meyakinkan tetapi salah;
  karena itu semua angka di laporan berasal dari berkas bukti.
- AI tidak boleh diminta membuat bukti palsu (tangkapan layar, log, atau tautan
  dashboard) untuk memenuhi tugas.
- Log yang mengandung data pribadi harus disamarkan terlebih dahulu; bila
  ragu, jangan dibagikan ke AI sama sekali.
- Prompt dan keluaran AI bukan pengganti pengujian di perangkat nyata, verifikasi
  dashboard Firebase, atau peninjauan keamanan oleh manusia.
