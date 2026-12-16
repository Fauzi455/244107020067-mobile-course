# Screenshot — Week 10 (layout mobile)

Semua screenshot diambil **satu per satu** (satu proses Chrome per langkah):
buka app → satu interaksi → screenshot → browser ditutup → langkah berikutnya.

Viewport: 390×780, DPR 2 → berkas 780×1560 px. Server statis di port 8124
(port 8123 sudah dipakai proses lain).

## Perintah

```powershell
cd C:\244107020067-mobile-course\10-week-10-ai-feature-integration
$env:FRESH='1'
$env:APP_URL='http://127.0.0.1:8124/'
node tool/screenshot_web.js screenshots/01_chat_kosong.png assistant_empty
```

Ganti nama berkas dan langkah (`assistant_local_answer`, `assistant_privacy`,
`assistant_api_key`, `assistant_forced_local`, `assistant_cache`) untuk langkah
berikutnya. Jangan jalankan dua langkah sekaligus.

## Daftar hasil

| # | Layar | Berkas |
|---|---|---|
| 1 | Chat kosong + saran pertanyaan + banner mode demo | `screenshots/01_chat_kosong.png` |
| 2 | Jawaban mode lokal (saran pertanyaan pertama) | `screenshots/02_jawaban_lokal.png` |
| 3 | Dialog privasi saat input mengandung NIK | `screenshots/03_privasi_diblokir.png` |
| 4 | Bottom sheet pengaturan API key + mode lokal | `screenshots/04_pengaturan_api_key.png` |
| 5 | Mode lokal dipaksa + jawaban dari aturan lokal | `screenshots/05_mode_lokal_dipaksa.png` |
| 6 | Jawaban kedua identik → label "Cache sesi" | `screenshots/06_cache_sesi.png` |

Verifikasi dimensi: semua 780×1560 px.
