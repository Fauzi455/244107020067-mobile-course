/// Contoh log sintetis untuk menguji dan mendemonstrasikan redaksi.
///
/// Semua nilai di bawah adalah placeholder yang tidak pernah dipakai layanan
/// nyata: NIK nol, nomor 0800, domain example.test, dan token berawalan DEMO_.
class DemoLogSamples {
  DemoLogSamples._();

  static const String raw =
      r'''2026-12-18T09:12:44+07:00 INFO login email=mahasiswa@example.test
2026-12-18T09:12:45+07:00 DEBUG Authorization: Bearer DEMO_ACCESS_TOKEN_SINTETIS
2026-12-18T09:12:46+07:00 INFO GET https://api.example.test/v1/notes?token=DEMO_SIGNATURE&expires=1893456000
2026-12-18T09:12:47+07:00 INFO profil nik=0000000000000000 phone=0800-0000-0000
2026-12-18T09:12:48+07:00 DEBUG payload={"password":"DEMO_PASSWORD","api_key":"DEMO_API_KEY"}
2026-12-18T09:12:49+07:00 WARN session=0123456789abcdef0123456789abcdef''';

  static const List<String> syntheticNote = <String>[
    'Data sintetis, bukan kredensial nyata.',
    'Tidak ada data pribadi atau token asli di layar ini.',
  ];
}
