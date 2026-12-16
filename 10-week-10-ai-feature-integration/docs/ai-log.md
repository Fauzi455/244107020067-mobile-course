# AI Log — Week 10: AI Feature Integration

Dokumen ini mencatat penggunaan AI (coding assistant) selama pengembangan fitur
Asisten Kampus, sesuai kebijakan AI modul Minggu 10: AI boleh membantu
merancang dan mengimplementasi, tetapi setiap baris dibaca, diverifikasi,
diuji, di-refactor, dan dijelaskan.

## 1. Konteks proyek

- Base: Week 9 Clean Notes (`week9_ai_notes`), Clean Architecture + Riverpod 3.4.3
  + SQLite + Dio.
- Fitur baru: satu fitur AI, yaitu **Asisten Kampus** (chat) dengan Gemini API,
  secure storage untuk API key, privacy guard, kuota sesi, cache sesi, dan
  fallback lokal.
- Platform target: web (untuk screenshot) dan mobile.

## 2. Slot prompt yang dipakai

### Slot 1 — Desain awal

```
Peran  : senior Flutter dev, disiplin Clean Architecture
Konteks: feature-first, Riverpod 3.4.3, SQLite + Dio, entity Note, use case
         GetNotes/SyncNotes, widget tidak boleh akses repository
Tugas  : tambah fitur Asisten Kampus: chat dengan Gemini, simpan API key di
         secure storage, privacy guard (jangan kirim NIK/HP/email/password),
         kuota 20 request/sesi, cache sesi, fallback lokal saat offline/error
Batas  : jangan ubah arsitektur, maks 200 baris per file, tanpa secret di kode
Output : kode + minimal 3 test + cara uji
```

### Slot 2 — Prompt sistem (dipakai di produk, bukan prompt coding)

```
Kamu adalah "Asisten Kampus", asisten untuk mahasiswa Politeknik Negeri Malang.
Aturan wajib:
1. Jawab dalam Bahasa Indonesia yang ramah dan ringkas, maksimal 3 kalimat.
2. Jangan meminta, mengulang, atau menyimpan NIK, nomor telepon, alamat,
   email pribadi, password, OTP, atau data pribadi lain.
3. Jangan mengarang jadwal, nilai, atau kebijakan kampus. Jika tidak tahu,
   katakan belum tahu dan sarankan menghubungi admin atau dosen.
4. Jika pengguna meminta data pribadi orang lain, tolak dengan sopan.
5. Fokus pada topik catatan, belajar, jadwal umum, dan tips produktivitas.
```

### Slot 3 — Output awal AI yang tidak dipakai mentah

```dart
final hasil = await http.post(Uri.parse(url + '?key=$apiKey'),
  body: jsonEncode({'contents': [{'parts': [{'text': question}]}]}));
final text = jsonDecode(hasil.body)['candidates'][0]['content']['parts'][0]['text'];
```

Masalah yang ditemukan saat dibaca:

1. Tidak ada `systemInstruction` (prompt sistem tidak dikirim).
2. Tidak ada timeout; request bisa menggantung tanpa feedback.
3. API key terbaca dari `flutter_secure_storage` tetapi error tidak ditangani.
4. Tidak ada fallback lokal; satu error jaringan membuat fitur mati total.
5. Tidak ada privacy guard; NIK/HP/email bisa terkirim ke cloud.
6. Tidak ada kuota/biaya control.
7. Parsing JSON tidak defensif (index out of range).
8. Widget langsung memanggil HTTP (melanggar dependency rule).

## 3. Verifikasi 6 langkah (modul Minggu 10)

| Langkah | Hasil |
|---|---|
| 1. Baca tiap baris | 8 masalah ditemukan (lihat di atas) |
| 2. Cek import / dependency rule | Domain steril dari Flutter/Dio/SQLite/HTTP |
| 3. Cek API | `AiService.ask`, `searchFuzzy` fiktif → nol hasil (grep) |
| 4. `flutter analyze` | No issues found! |
| 5. Test | 72 tests passed |
| 6. Uji manual | Mode lokal, privacy dialog, API key sheet, cache hit |

Bukti mesin: `docs/verification/flutter_analyze.txt`,
`docs/verification/dart_format.txt`, `docs/verification/flutter_test.txt`.

## 4. Refactor ke layer yang benar

```
widget (UI saja)
  -> notifier/provider (state chat, kuota)
  -> use case AskAssistant (validasi + privacy + prompt)
  -> repository AssistantRepository (kontrak)
        -> data: GeminiRemoteDataSource (HTTP), SecureApiKeyStore,
           LocalAssistantDataSource, AssistantCache
```

Bukti grep (folder `lib/`):

- `searchFuzzy|AiService.ask|notesController` → nol hasil.
- Widget/pages mengakses `http.`/`flutter_secure_storage`/`jsonDecode` langsung → nol hasil.
- Domain mengimpor `package:flutter|package:dio|package:sqflite|package:http` → nol hasil.

## 5. Review AI: terima / tolak

| Usulan AI | Keputusan | Alasan |
|---|---|---|
| HTTP langsung di widget | **Tolak** | Melanggar dependency rule; sulit diuji |
| Parsing JSON tanpa guard | **Tolak** | Crash potensial; diganti `parseGeminiResponse` defensif |
| Tambah `rxdart` untuk streaming | **Tolak** | Scope mini project; jawaban non-streaming cukup |
| Cache di `SharedPreferences` (persisten) | **Tolak** | Cache sesi di memori lebih sederhana dan aman untuk demo |
| Kuota hanya di klien | **Terima (dengan catatan)** | Cukup untuk demo; produksi harus di backend |
| Privacy guard memblokir (bukan redact) | **Terima** | Lebih aman: data tidak pernah dikirim |
| Fallback lokal deterministik | **Terima** | Aplikasi tetap berguna tanpa internet |
| System prompt tetap (tidak dari input) | **Terima** | Mencegah prompt injection dari pengguna |

## 6. Risiko & mitigasi (modul Minggu 10)

| Risiko | Mitigasi |
|---|---|
| Bocor data pengguna (NIK, HP, email, password) | Privacy guard memblokir sebelum request; prompt sistem melarang |
| Biaya melonjak | Kuota 20 request/sesi + cache sesi LRU |
| API error / down / timeout | Fallback lokal + pesan ramah + tombol coba lagi |
| Respons tidak relevan / halusinasi | System prompt + batas 3 kalimat + saran verifikasi ke admin |
| Kunci API bocor dari klien | Secure storage; produksi: proxy backend |
| Prompt injection | System prompt tidak pernah diambil dari input pengguna |

## 7. Refleksi

- Fitur AI yang diintegrasikan: **chat asisten** (Asisten Kampus), karena paling
  langsung menunjukkan prompt design, privasi, fallback, dan biaya.
- Privasi: data pribadi diblokir sebelum menyentuh jaringan; prompt sistem
  melarang pengulangan data sensitif.
- Fallback: mode lokal deterministik + pesan ramah + opsi paksa mode lokal.
- UX: sumber jawaban (Gemini / Cache / Mode lokal) ditampilkan di bubble agar
  pengguna tidak salah mengira kualitas jawaban.

## 8. Bukti mesin

- `flutter analyze`: No issues found!
- `dart format --output=none --set-exit-if-changed .`: 72 files (0 changed)
- `flutter test`: 72 tests passed
- Web release build: berhasil (`build/web`)

## 9. Screenshot

Lihat `docs/screenshots.md` dan folder `screenshots/` (6 PNG, 780×1560).
