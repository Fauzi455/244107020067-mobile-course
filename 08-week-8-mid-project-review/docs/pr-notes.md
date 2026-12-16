# Catatan Pull Request dan Perintah Git

Dokumen ini menyimpan perintah yang dijalankan beserta keluaran pentingnya,
supaya alur branch -> commit -> review -> merge bisa direproduksi.

---

## 1. Sebelum bekerja

```text
$ git status
On branch main
Your branch is up to date with 'origin/main'.

$ git branch -a
* main
  remotes/origin/HEAD -> origin/main
  remotes/origin/main
```

Tidak ada `develop`. Langkah pertama adalah membuatnya dari `main` satu kali,
lalu tidak menyentuh `main` lagi.

```bash
git checkout -b develop
```

---

## 2. PR #1 — bootstrap workspace

```bash
git checkout develop
git checkout -b chore/week8-baseline
# salin project akhir Week 7, rapikan nama package
git add 08-week-8-mid-project-review
git commit -m "chore(week8): bootstrap workspace review dari project akhir Week 7"
```

Keluaran commit:

```text
[chore/week8-baseline 0b47106] chore(week8): bootstrap workspace review dari project akhir Week 7
 103 files changed
 create mode 100644 08-week-8-mid-project-review/lib/main.dart
 ...
```

Merge ke `develop`:

```bash
git checkout develop
git merge --no-ff chore/week8-baseline \
  -m "Merge PR #1: chore(week8) bootstrap workspace review"
git branch -d chore/week8-baseline
```

---

## 3. PR #2 — validasi judul kosong

```bash
git checkout develop
git checkout -b feat/notes-validation
# ubah dialog, tambah core/note_validator.dart + test
git add \
  08-week-8-mid-project-review/lib/core/note_validator.dart \
  08-week-8-mid-project-review/test/note_validator_test.dart \
  08-week-8-mid-project-review/lib/features/notes/presentation/widgets/note_editor_dialog.dart
git commit -m "feat(notes): validasi judul kosong + test"
```

Ukuran diff:

```text
 .../lib/core/note_validator.dart                   | 24 +++++++++++++++++
 .../presentation/widgets/note_editor_dialog.dart   | 17 +++++++++---
 .../test/note_validator_test.dart                  | 31 ++++++++++++++++++++++
 3 files changed, 69 insertions(+), 3 deletions(-)
```

Merge setelah review:

```bash
git checkout develop
git merge --no-ff feat/notes-validation \
  -m "Merge PR #2: feat(notes) validasi judul kosong + test"
git branch -d feat/notes-validation
```

---

## 4. PR #3 — dokumentasi dan CI

```bash
git checkout develop
git checkout -b docs/week8-review
# README, docs/, .github/workflows/ci.yml, screenshot
git add 08-week-8-mid-project-review .github/workflows/ci.yml
git commit -m "docs(week8): checklist review, peta issue/PR, dan bukti verifikasi"
```

Merge:

```bash
git checkout develop
git merge --no-ff docs/week8-review \
  -m "Merge PR #3: docs(week8) checklist review dan bukti verifikasi"
git branch -d docs/week8-review
```

---

## 5. Graph akhir

```text
$ git log --oneline --graph -8
*   <merge> Merge PR #3: docs(week8) checklist review dan bukti verifikasi
|\
| * <hash> docs(week8): checklist review, peta issue/PR, dan bukti verifikasi
|/
*   <merge> Merge PR #2: feat(notes) validasi judul kosong + test
|\
| * 95ca61a feat(notes): validasi judul kosong + test
|/
*   f4c852e Merge PR #1: chore(week8) bootstrap workspace review
|\
| * 0b47106 chore(week8): bootstrap workspace review dari project akhir Week 7
|/
* c6595d8 feat(week6): Campus Notify — autentikasi, keamanan token, dan FCM
```

Branch yang tersisa setelah pekerjaan:

```text
$ git branch
* develop
  main
```

---

## 6. Hal yang sengaja tidak dilakukan

- Tidak ada `git push` dari lingkungan tugas karena tidak ada kredensial remote.
- Tidak ada commit langsung ke `main`.
- Tidak ada `git add .` dari root; hanya folder Week 8 dan workflow yang
  ditambahkan, sehingga artefak build minggu lain tidak ikut masuk.
- Tidak ada merge PR berstatus `request changes`; R1 diperbaiki lebih dulu.
