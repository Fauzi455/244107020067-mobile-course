// PRIVACY GUARD (Minggu 10) - fungsi murni, tanpa Flutter/HTTP.
//
// Tujuan: mencegah data pribadi dikirim ke AI API. Deteksi bersifat heuristik
// (bukan jaminan), jadi UI tetap menampilkan peringatan agar pengguna tidak
// menempel data sensitif. Aturan ini diuji langsung tanpa widget.

class SensitiveDataHit {
  const SensitiveDataHit({required this.label, required this.message});

  final String label;
  final String message;
}

final RegExp _nik = RegExp(r'\b\d{16}\b');
final RegExp _phone = RegExp(r'(?:\+62|62|0)8[1-9][0-9]{7,11}\b');
final RegExp _email = RegExp(r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}');
final RegExp _credential = RegExp(
  r'\b(?:password|passwd|kata\s+sandi|pin|otp)\b\s*[:=]\s*\S+',
  caseSensitive: false,
);

/// Mengembalikan jenis data sensitif pertama yang ditemukan, atau `null`.
SensitiveDataHit? detectSensitiveData(String input) {
  if (_nik.hasMatch(input)) {
    return const SensitiveDataHit(
      label: 'NIK',
      message:
          'Pertanyaan mengandung angka 16 digit yang mirip NIK. '
          'Hapus NIK sebelum mengirim ke AI.',
    );
  }
  if (_phone.hasMatch(input)) {
    return const SensitiveDataHit(
      label: 'nomor telepon',
      message:
          'Pertanyaan mengandung nomor telepon. '
          'Ganti dengan nama peran, mis. "panitia", tanpa nomor.',
    );
  }
  if (_email.hasMatch(input)) {
    return const SensitiveDataHit(
      label: 'email',
      message:
          'Pertanyaan mengandung alamat email. '
          'Hapus email pribadi sebelum mengirim ke AI.',
    );
  }
  if (_credential.hasMatch(input)) {
    return const SensitiveDataHit(
      label: 'password/PIN/OTP',
      message:
          'Pertanyaan mengandung password, PIN, atau OTP. '
          'Jangan pernah mengirim kredensial ke layanan AI.',
    );
  }
  return null;
}
