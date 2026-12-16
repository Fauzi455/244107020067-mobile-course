# Prompt review AI (disimpan apa adanya)

Prompt ini diberikan ke AI coding assistant sebelum PR #2 diminta review
manusia. Tujuannya bukan menggantikan reviewer, melainkan mencari kandidat
temuan lebih cepat.

```text
Review PR Flutter ini sebagai senior Flutter dev.
Konteks: feature-first Clean Architecture (presentation -> domain <- data),
Riverpod, GoRouter, SQLite + Dio.
Fokus: kebenaran, arsitektur, dan test. Abaikan style.
Berikan 5 temuan teratas + level (blocker/saran)
+ alasan + usulan potongan kode perbaikan.
```

Konteks tambahan yang disertakan ke AI:

- Diff PR: `note_editor_dialog.dart`, `core/note_validator.dart`,
  `test/note_validator_test.dart`.
- Aturan Week 7: `domain` dan `core` tidak boleh mengimpor Flutter/Dio/SQLite.
- Keputusan sebelumnya: CRUD satu baris dipanggil langsung ke repository,
  use case hanya untuk aturan bisnis yang menggabungkan langkah.
