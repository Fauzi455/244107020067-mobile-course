// Dialog tambah/edit catatan.
//
// Widget presentasi yang hanya berbicara dengan notifier (`notesProvider`),
// bukan dengan repository/SQLite. Dipakai halaman daftar maupun detail.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/note_validator.dart';
import '../../domain/entities/note.dart';
import '../providers/notes_providers.dart';

/// Menampilkan dialog editor. Mengembalikan true bila tersimpan.
Future<bool> showNoteEditor(BuildContext context, {Note? existing}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => NoteEditorDialog(existing: existing),
  );
  return result ?? false;
}

class NoteEditorDialog extends ConsumerStatefulWidget {
  const NoteEditorDialog({super.key, this.existing});

  final Note? existing;

  @override
  ConsumerState<NoteEditorDialog> createState() => _NoteEditorDialogState();
}

class _NoteEditorDialogState extends ConsumerState<NoteEditorDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  String? _titleError;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.existing?.title ?? '',
    );
    _bodyController = TextEditingController(text: widget.existing?.body ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final error = validateNoteTitle(_titleController.text);
    if (error != null) {
      setState(() => _titleError = error);
      return;
    }
    final title = _titleController.text.trim();
    setState(() => _titleError = null);
    final notifier = ref.read(notesProvider.notifier);
    final existing = widget.existing;
    try {
      if (existing == null) {
        await notifier.add(title, _bodyController.text.trim());
      } else {
        await notifier.edit(
          existing.copyWith(title: title, body: _bodyController.text.trim()),
        );
      }
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return AlertDialog(
      title: Text(isEdit ? 'Edit catatan' : 'Catatan baru'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _titleController,
            autofocus: true,
            textInputAction: TextInputAction.next,
            onChanged: (_) {
              if (_titleError != null) {
                setState(() => _titleError = null);
              }
            },
            decoration: InputDecoration(
              labelText: 'Judul',
              hintText: 'mis. Belanja mingguan',
              errorText: _titleError,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _bodyController,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Isi',
              hintText: 'Tuliskan detail catatan...',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _save, child: const Text('Simpan')),
      ],
    );
  }
}
