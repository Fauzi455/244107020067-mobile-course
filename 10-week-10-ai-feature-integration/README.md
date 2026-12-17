# Week 10 — AI Feature Integration (Asisten Kampus)

## Fitur

- Chat asisten dengan system prompt tetap (Bahasa Indonesia, maks. 3 kalimat).
- API key disimpan lewat `flutter_secure_storage` (tidak di kode sumber).
- Privacy guard: pertanyaan yang mengandung NIK, nomor HP, email, password/PIN/OTP
  diblokir sebelum dikirim ke AI.
- Kuota 20 request per sesi (mitigasi biaya).
- Cache sesi (LRU sederhana) untuk pertanyaan identik.
- Fallback lokal deterministik saat API key belum diatur / offline / error.
- Indikator sumber jawaban (Gemini / Cache sesi / Mode lokal) di setiap bubble.
- Mode "Paksa mode lokal" untuk demo offline.

## Struktur

```
lib/
  core/                       # Failure, format, utils
  features/
    assistant/                # fitur AI (domain/data/presentation)
    home/                     # shell + bottom nav (4 tab)
    notes/                    # Week 9 (search) tetap ada
    posts/ settings/ ...
docs/
  ai-log.md                   # prompt, output AI, verifikasi, accept/reject
  screenshots.md              # prosedur screenshot
  verification/               # bukti mesin
screenshots/                  # 6 PNG layout mobile
test/                         # 72 tests
```

## Tabel risiko & mitigasi

| Risiko | Mitigasi |
|---|---|
| Bocor data pengguna (NIK, HP, email, password) | Privacy guard memblokir sebelum request; system prompt melarang |
| Biaya melonjak | Kuota 20 request/sesi + cache sesi LRU |
| API error / down / timeout | Fallback lokal + pesan ramah + opsi coba lagi |
| Respons tidak relevan / halusinasi | System prompt + batas 3 kalimat + saran verifikasi ke admin |
| Kunci API bocor dari klien | Secure storage; produksi: proxy backend |
| Prompt injection | System prompt tidak pernah diambil dari input pengguna |

## Menjalankan

```bash
flutter pub get
flutter run -d chrome
```


## Screenshot

Lihat `docs/screenshots.md` dan folder `screenshots/` (6 PNG, 780×1560 px).

## Catatan privasi

Jangan pernah menempelkan NIK, nomor HP, alamat, email, password, atau OTP ke
kolom chat. Fitur ini memblokir pengiriman, tetapi pencegahan terbaik ada pada
kebiasaan pengguna.
