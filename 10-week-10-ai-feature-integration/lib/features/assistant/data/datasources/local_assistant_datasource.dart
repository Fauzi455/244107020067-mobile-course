// FALLBACK LOKAL (data layer).
//
// Jawaban deterministik tanpa jaringan. Dipakai saat API key belum diatur,
// perangkat offline, mode lokal dipaksa, atau Gemini error. Ini bukan model
// AI: hanya aturan kata kunci agar aplikasi tetap berguna dan dapat diuji.

class LocalAssistantDataSource {
  const LocalAssistantDataSource();

  String answer(String question) {
    final q = question.toLowerCase();

    if (RegExp(r'\b(halo|hai|hi|pagi|siang|sore|malam)\b').hasMatch(q)) {
      return 'Halo! Saya Asisten Kampus dalam mode lokal. '
          'Tanyakan seputar catatan, belajar, atau tips produktivitas.';
    }

    if (q.contains('clean architecture') || q.contains('arsitektur')) {
      return 'Clean Architecture memisahkan presentation, domain, dan data. '
          'Aturan bisnis berada di domain, sedangkan UI dan database menjadi '
          'detail yang bisa diganti. Pada project ini, widget tidak memanggil '
          'SQLite secara langsung.';
    }

    if (q.contains('jadwal') || q.contains('kuliah')) {
      return 'Mode lokal tidak memiliki akses ke jadwal kampus. '
          'Buka portal akademik atau hubungi admin program studi untuk jadwal '
          'terbaru, lalu simpan ringkasannya di Catatan.';
    }

    if (q.contains('catatan') || q.contains('ringkas')) {
      return 'Gunakan tab Catatan untuk menyimpan ringkasan. '
          'Tulis judul yang spesifik, lalu isi dengan 3-5 poin utama agar mudah '
          'dicari kembali melalui fitur pencarian.';
    }

    if (q.contains('belajar') || q.contains('tips') || q.contains('fokus')) {
      return 'Coba teknik 25 menit fokus lalu 5 menit istirahat. '
          'Matikan notifikasi, tulis satu tujuan kecil, dan catat hal yang belum '
          'dipahami untuk ditanyakan kepada dosen.';
    }

    if (q.contains('siapa') && q.contains('kamu')) {
      return 'Saya Asisten Kampus versi lokal, bukan model AI cloud. '
          'Saya menjawab dari aturan bawaan dan tidak menyimpan data pribadi.';
    }

    return 'Mode lokal belum punya jawaban khusus untuk pertanyaan itu. '
        'Coba tanyakan tentang catatan, belajar, atau Clean Architecture. '
        'Tambahkan API key Gemini untuk jawaban yang lebih luas.';
  }
}
