// Halaman daftar catatan (tab "Catatan").
//
// Versi bersih hasil refactor: TIDAK ADA SQL, Dio, JSON, atau formatting
// tanggal mentah di file ini. Halaman hanya membaca state dan memanggil
// notifier — sesuai "Definisi selesai" modul Minggu 7.
//
// Minggu 9: daftar penuh (`notesProvider`) dipisah dari daftar tampil
// (`filteredNotesProvider`). Pemisahan ini membuat halaman dapat membedakan
// database kosong dari hasil pencarian kosong tanpa memfilternya di widget.
// Menampilkan state: loading, error (+ retry), empty database, empty search,
// dan success.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/failures.dart';
import '../../../../routes.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../providers/notes_providers.dart';
import '../widgets/note_editor_dialog.dart';
import '../widgets/note_tile.dart';
import '../widgets/notes_search_empty.dart';
import '../widgets/notes_search_field.dart';

class NotesPage extends ConsumerWidget {
  const NotesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notesAsync = ref.watch(notesProvider);
    final visibleAsync = ref.watch(filteredNotesProvider);
    final query = ref.watch(searchQueryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catatan'),
        actions: const [_NotesStatusActions()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showNoteEditor(context),
        icon: const Icon(Icons.add),
        label: const Text('Catatan'),
      ),
      body: Column(
        children: [
          const NotesSearchField(),
          Expanded(
            child: visibleAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => _ErrorView(
                message: userMessage(err),
                onRetry: () => ref.invalidate(notesProvider),
              ),
              data: (visible) {
                final allNotesEmpty = notesAsync.value?.isEmpty ?? false;
                if (allNotesEmpty) {
                  return const _EmptyNotes();
                }
                if (visible.isEmpty) {
                  return NotesSearchEmpty(
                    query: query.trim(),
                    onClear: () =>
                        ref.read(searchQueryProvider.notifier).clear(),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 96),
                  itemExtent: 92,
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final note = visible[index];
                    return NoteTile(
                      note: note,
                      onTap: () =>
                          context.push(AppRoutes.noteDetail(note.id ?? 0)),
                      onDelete: () =>
                          _confirmDelete(context, ref, note.id ?? 0),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    int id,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus catatan?'),
        content: const Text('Catatan akan dihapus permanen dari perangkat.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(notesProvider.notifier).remove(id);
    }
  }
}

class _NotesStatusActions extends ConsumerWidget {
  const _NotesStatusActions();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Minggu 11: `select` membatasi rebuild pada badge saja, bukan seluruh
    // halaman catatan, saat jumlah catatan kotor berubah.
    final dirtyCount = ref.watch(
      dirtyCountProvider.select((value) => value.value ?? 0),
    );
    final forceOffline = ref.watch(
      forceOfflineProvider.select((value) => value),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (forceOffline)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Chip(
              avatar: Icon(Icons.wifi_off, size: 16),
              label: Text('Offline'),
              visualDensity: VisualDensity.compact,
            ),
          ),
        Badge.count(
          count: dirtyCount,
          isLabelVisible: dirtyCount > 0,
          child: IconButton(
            tooltip: 'Sinkronkan',
            icon: const Icon(Icons.sync),
            onPressed: () => _sync(context, ref),
          ),
        ),
      ],
    );
  }

  Future<void> _sync(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final count = await ref.read(syncControllerProvider.notifier).sync();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            count == 0
                ? 'Semua catatan sudah sinkron.'
                : '$count catatan berhasil disinkronkan.',
          ),
        ),
      );
    } on FailureException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.failure.message)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Sinkronisasi gagal: $e')));
    }
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 40),
            const SizedBox(height: 12),
            Text(
              'Gagal membaca database lokal.\n$message',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: const Text('Coba lagi')),
          ],
        ),
      ),
    );
  }
}

class _EmptyNotes extends StatelessWidget {
  const _EmptyNotes();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.note_add_outlined,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text('Belum ada catatan', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              'Ketuk tombol "Catatan" di bawah untuk menambah. '
              'Semua catatan tersimpan di perangkat dan tetap bisa '
              'dibuka tanpa internet.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
