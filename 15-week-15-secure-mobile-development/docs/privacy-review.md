# Privacy Review - Amanah (Week 15)

Review ini menilai bagaimana Amanah memperlakukan data pribadi: data apa
yang dikumpulkan, untuk tujuan apa, di mana disimpan, berapa lama, saluran
mana yang berisiko bocor, dan apa yang belum terpenuhi. Acuan normatif yang
dipakai adalah prinsip minimisasi data dan UU No. 27 Tahun 2022 tentang
Pelindungan Data Pribadi (UU PDP), sejauh relevan untuk sebuah demo
praktikum yang tidak memproses data nyata.

## 1. Ringkasan eksekutif

- **Tidak ada data pribadi nyata** yang diproses atau disimpan. Semua
  contoh log, token, email, NIK, nomor telepon, dan aktivitas sesi bersifat
  sintetis (`DEMO_*`, `example.test`, NIK nol, nomor `0800-0000-0000`).
- **Minimisasi data diterapkan**: aplikasi tidak meminta izin lokasi,
  kontak, kamera, mikrofon, atau penyimpanan eksternal. Izin Android hanya
  `INTERNET`. Tidak ada SDK analitik, iklan, crash reporting, atau Firebase.
- **Tidak ada pengiriman data ke pihak ketiga** saat ini: `AppConfig`
  mengarah ke `https://api.example.test` dan tidak ada panggilan jaringan
  nyata di kode.
- **Saluran kebocoran utama sudah dikendalikan di klien**: penyimpanan
  sesi (secure storage di perangkat, memori di web demo), log (redaksi 9
  pola, log sistem hanya debug), layar tab Sesi (`FLAG_SECURE`), backup
  (`allowBackup=false` + `dataExtractionRules`), dan artefak/bukti (token
  tersamarkan, data sintetis).
- **Belum ada kepatuhan formal** seperti kebijakan privasi dalam aplikasi,
  alur persetujuan, atau mekanisme penghapusan akun - wajar untuk demo tanpa
  data nyata, tetapi wajib sebelum aplikasi dipakai mahasiswa sungguhan
  (R-12 di [`risk-register.md`](risk-register.md)).

## 2. Inventaris data dan klasifikasi

Klasifikasi mengikuti tingkatan pada modul: Publik, Internal, Konfidensial,
Terbatas.

| Data | Contoh di Amanah (sintetis) | Klasifikasi | Sumber | Tujuan | Lokasi | Retensi |
| --- | --- | --- | --- | --- | --- | --- |
| Token akses | `DEMO_ACCESS_<timestamp>_<hex>` | Terbatas | Dibuat lokal oleh `SessionController` | Demonstrasi siklus hidup sesi (TTL 15 menit) | `SecureSessionVault` di perangkat; memori tab di web | Sampai logout, rotasi, atau hapus aplikasi |
| Token refresh | `DEMO_REFRESH_<timestamp>_<hex>` | Terbatas | Sama seperti di atas | Demonstrasi rotasi (TTL 7 hari) | Sama seperti token akses | Sampai logout, rotasi, atau hapus aplikasi |
| Metadata sesi | `issued_at`, TTL akses/refresh | Internal | Turunan token | Menampilkan waktu kedaluwarsa dan audit | Secure storage (tiga kunci tambahan) | Sama seperti token |
| Audit sesi di memori | Waktu + pesan aktivitas, maks. 12 entri | Internal | `SessionController` | Transparansi tindakan di UI | Memori proses saja | Dihapus saat aplikasi ditutup |
| Log demo dan hasil redaksi | Email, NIK, nomor, token, signed URL, ID hex | Terbatas (semula) -> tersamarkan | `DemoLogSamples.raw` sintetis | Demonstrasi `LogRedactor` | Memori tab Log Aman; tidak persisten | Dihapus saat tombol Bersihkan atau tab ditutup |
| Buffer `SafeLog` | Pesan yang sudah diredaksi + jumlah penyamaran | Internal | `LogConsoleController` | Audit lokal | Memori proses; log sistem hanya saat debug | Dihapus saat Bersihkan/tutup aplikasi |
| Konfigurasi aplikasi | `API_BASE_URL`, `APP_ENV` | Internal (bukan rahasia) | `--dart-define` saat build | Menentukan endpoint dan label lingkungan | Terkompilasi di artefak | Selama masa build |
| Catatan/sesi mahasiswa | Konten tab Beranda/Sesi (contoh dan penjelasan) | Konfidensial (rencana) | Konten statis di aplikasi | Edukasi alur vault | Kode aplikasi; tidak ada input pengguna nyata | Statis |

Tidak ada data yang dibagikan ke pihak ketiga, dijual, atau digunakan
untuk profiling/iklan. Tidak ada `google-services.json`, SDK Firebase,
Crashlytics, analytics, atau izin akses kontak/lokasi.

## 3. Alur data

```text
[Pengguna/demo]
   |  menekan Simpan/Rotasi/Logout (tab Sesi)
   v
SessionController --token sintetis--> SessionVault
   |                                    |-- perangkat: SecureSessionVault -> Keystore/Keychain
   |                                    +-- web demo: MemorySessionVault (memori tab)
   +--> audit sesi di memori (tanpa token utuh) --> UI (token hanya 4 karakter terakhir)

[Pengguna] menekan Muat mentah / Redaksi (tab Log Aman)
   v
DemoLogSamples.raw (sintetis) --redaksi 9 pola--> hasil tampil di panel
   +--> SafeLog (buffer memori, pesan sudah diredaksi)
          +--> dart:developer log HANYA bila kDebugMode

[Pengguna] berpindah tab
   v
HomeShell --> ScreenGuard --> perangkat Android: MethodChannel --> MainActivity FLAG_SECURE
                         +-- web/ lainnya: Noop (tidak diklaim aktif)

Aplikasi tidak mengirim data ke jaringan; API_BASE_URL hanyalah konfigurasi tervalidasi.
```

## 4. Penilaian terhadap prinsip privasi

| Prinsip | Penerapan di Amanah | Kesenjangan / catatan |
| --- | --- | --- |
| **Tujuan terbatas** | Data demo hanya untuk edukasi keamanan dan tampilan fitur; tidak ada profiling atau pemasaran. | Belum ada kebijakan tertulis di dalam aplikasi untuk pengguna akhir. |
| **Minimisasi data** | Izin hanya `INTERNET`; tidak ada input data pribadi nyata; contoh log memakai NIK nol/email `example.test`; hanya 5 kunci yang disimpan untuk sesi. | Untuk fitur nyata, perlu kajian field minimal yang benar-benar dibutuhkan. |
| **Transparansi** | Label di UI menyatakan mode penyimpanan ("Keystore / Keychain perangkat" vs "Demo memori sesi (web)"), peringatan `--dart-define` bukan rahasia, dan daftar keterbatasan di tab Hardening. Dokumen `docs/` menjelaskan alur data. | Belum ada halaman kebijakan privasi/layar informasi bagi pengguna. |
| **Persetujuan** | Tidak diperlukan untuk data sintetis yang tidak merujuk orang nyata. | Untuk data mahasiswa nyata: perlu dasar hukum (persetujuan/kontrak pendidikan), informasi tujuan, dan mekanisme penarikan persetujuan sesuai konteks. |
| **Retensi** | Data sesi dihapus saat logout; buffer log dihapus saat Bersihkan/tutup aplikasi; token web hilang saat tab ditutup. | Token di perangkat bertahan sampai logout/rotasi/hapus aplikasi (perilaku wajar secure storage); perlu kebijakan retensi dan pembersihan otomatis saat sesi kedaluwarsa di produksi. |
| **Keamanan** | Secure storage, redaksi log, `FLAG_SECURE`, backup diblokir, HTTPS wajib, tanpa CA pengguna, obfuscation rilis. | Verifikasi dinamis perangkat belum dilakukan (R-01); otorisasi server belum ada (R-02); pinning belum ada (R-03). |
| **Akses & kontrol pengguna** | Pengguna dapat logout (menghapus kunci) dan membersihkan log. | Belum ada hapus akun/data penuh, ekspor data, atau koreksi data; belum ada backend. |
| **Akuntabilitas** | Review ini, threat model, risk register, dan bukti verifikasi tersedia di repo. | Belum ada penunjukan pengendali/pemroses data, DPIA, atau kontak privasi. |

## 5. Saluran berisiko dan pengendaliannya

| Saluran | Risiko | Kontrol saat ini | Bukti / status |
| --- | --- | --- | --- |
| Penyimpanan lokal | Token terbaca di SharedPreferences/file biasa | `SecureSessionVault` + `flutter_secure_storage` 11.2.0 tanpa fallback; web demo memakai memori dan berlabel jujur | SEC-001; test vault/controller; H-08; dinamis tertunda (R-01) |
| Backup & transfer perangkat | Token ikut tercadangkan/dipindahkan | `allowBackup=false`, `fullBackupContent=false`, `dataExtractionRules` (cloud-backup & device-transfer) | SEC-003; H-01/H-02; `artifacts.txt` |
| Log sistem & buffer | Token/PII bocor lewat log | `LogRedactor` 9 pola; `SafeLog` meredaksi sebelum menyimpan; log sistem hanya `kDebugMode`; 0 `print`/`debugPrint` | SEC-002; 74 test; H-09/H-10; screenshot `09`/`10` |
| Tampilan UI | Token utuh terlihat atau terbagikan lewat screenshot | Token hanya 4 karakter terakhir (`maskToken`); tab Sesi memakai `FLAG_SECURE` di Android | SEC-005; test tokens/screen guard/widget; dinamis tertunda (R-01) |
| Layar background/recents | Cuplikan tab Sesi terlihat | `FLAG_SECURE` aktif saat tab Sesi; dilepas saat keluar/dispose | SEC-005; R-07 (cakupan Android/tab Sesi) |
| Clipboard | Token/rahasia tersalin tanpa sadar | Tidak ada fitur salin token di aplikasi; tidak ada pemanggilan clipboard | Diperiksa manual pada kode; tidak ada dependensi clipboard |
| Jaringan | Penyadapan/HTTP polos | `usesCleartextTraffic=false`, network security config hanya CA sistem, `AppConfig` wajib HTTPS | SEC-003/SEC-009; H-03/H-04/H-11 |
| Artefak & screenshot | Nilai sensitif terlihat di APK/gambar | Simbol di luar APK; screenshot hanya data sintetis dan token tersamarkan; `secrets.txt` 0 temuan | SEC-004/SEC-006; 13 screenshot aplikasi diperiksa satu per satu |
| Pihak ketiga | SDK mengirim data tanpa diketahui | Tidak ada SDK analytics/Firebase/iklan; dependensi utama hanya `flutter_secure_storage`, `material_ui`, `cupertino_icons`, dan tooling Puppeteer lokal | `pubspec.yaml`, `pubspec.lock`, `artifacts.txt` |
| AI | Data sensitif masuk prompt/AI | Hanya potongan kode dan contoh sintetis yang dipakai; tidak ada token/kredensial/URL privat/nama pengguna | [`ai-review.md`](ai-review.md) |

## 6. Praktik di bukti dan screenshot

- Seluruh 13 screenshot aplikasi diambil dari build web yang memakai
  `MemorySessionVault`; token yang tampil adalah `DEMO_*` sintetis dan
  disamarkan menjadi empat karakter terakhir. Tidak ada data pribadi nyata.
- Contoh log mentah di screenshot `09-log-mentah.png` sengaja memuat
  placeholder sintetis untuk membuktikan redaksi; screenshot `10-log-redaksi.png`
  menunjukkan hasil yang sudah tersamarkan. Keduanya tidak memuat rahasia
  nyata.
- Dokumen tidak memuat token, kredensial, keystore, `google-services.json`,
  atau data pribadi. Sertifikat debug di `signing.txt` hanyalah sertifikat
  publik debug scaffold, bukan rahasia.
- File `key.properties`, `*.jks`, `*.keystore`, `.env`, dan konfigurasi cloud
  di-ignore dan tidak ada di repo.

## 7. Kesenjangan dan rekomendasi sebelum data nyata

1. **Kebijakan privasi & pemberitahuan** - jelaskan data yang dikumpulkan
   (identitas, catatan, token sesi), tujuan, penerima, retensi, hak pengguna,
   dan kontak pengendali data.
2. **Dasar hukum & persetujuan** - tentukan dasar hukum sesuai konteks
   kampus; jangan memakai persetujuan sebagai formalitas bila dasar hukum
   lain berlaku.
3. **Hak subjek data** - sediakan mekanisme akses, koreksi, penghapusan
   akun/data, dan penarikan persetujuan; sinkronkan penghapusan di klien
   dan server.
4. **Retensi & pembersihan** - tetapkan TTL sesi di server, hapus otomatis
   token kedaluwarsa di klien, dan jadwalkan pembersihan log/backup.
5. **Keamanan server** - otorisasi per objek, enkripsi at-rest/in-transit,
   pencabutan token, audit akses, dan pengujian IDOR (R-02, R-10).
6. **DPIA & pemroses data** - lakukan penilaian dampak bila memproses data
   akademik dalam skala besar; atur peran pengendali/pemroses dan kontrak
   bila memakai layanan pihak ketiga.
7. **Evaluasi SDK pihak ketiga** - bila nanti menambah analytics/crash
   reporting, terapkan minimisasi, persetujuan, dan konfigurasi opt-out
   sebelum mengaktifkannya; jangan pernah mengirim token/PII ke log.
8. **Uji perangkat** - selesaikan R-01 agar kontrol penyimpanan, backup,
   dan proteksi layar terbukti secara dinamis.

## 8. Kesimpulan

Untuk lingkup praktikum dengan data sintetis, praktik privasi Amanah sudah
proporsional: minimisasi diterapkan, tidak ada pengiriman ke pihak ketiga,
dan saluran kebocoran utama dikendalikan dengan bukti yang dapat
direproduksi. Status kepatuhan formal UU PDP **belum terpenuhi** dan tidak
diklaim terpenuhi; hal ini dicatat sebagai R-12 dan harus diselesaikan
sebelum aplikasi memproses data mahasiswa nyata.
