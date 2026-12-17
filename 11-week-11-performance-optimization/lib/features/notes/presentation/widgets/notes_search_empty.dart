// Empty state khusus HASIL PENCARIAN (Minggu 9).
//
// Dibedakan dari empty state database: "Belum ada catatan" berarti pengguna
// belum punya data, sedangkan "Tidak ada catatan yang cocok" berarti data ada
// tetapi query tidak menemukan judul yang sesuai. Perbedaan ini adalah temuan
// review AI yang diterima karena mencegah pengguna mengira catatannya hilang.

import 'package:material_ui/material_ui.dart';

class NotesSearchEmpty extends StatelessWidget {
  const NotesSearchEmpty({super.key, required this.query, this.onClear});

  final String query;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      key: const Key('notes-search-empty'),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_outlined,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Tidak ada catatan yang cocok',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Tidak ada judul yang mengandung "$query". '
              'Coba kata kunci lain atau hapus pencarian.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            if (onClear != null) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                key: const Key('notes-search-clear-empty'),
                onPressed: onClear,
                icon: const Icon(Icons.close),
                label: const Text('Hapus pencarian'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
