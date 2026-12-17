import 'package:material_ui/material_ui.dart';

import '../../core/task_title.dart';
import '../../domain/entities/task.dart';

/// Dialog tambah tugas.
///
/// Dialog tidak mengenal repository. Ia hanya memanggil [onSubmit] dan
/// menampilkan pesan yang dikembalikan, sehingga aturan bisnis tetap berada di
/// use case dan dialog mudah diuji secara terpisah.
class AddTaskDialog extends StatefulWidget {
  const AddTaskDialog({super.key, required this.onSubmit});

  /// Mengembalikan pesan kesalahan, atau `null` bila penyimpanan berhasil.
  final Future<String?> Function(String title, TaskCategory category) onSubmit;

  @override
  State<AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<AddTaskDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  TaskCategory _category = TaskCategory.kuliah;
  String? _errorMessage;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final error = await widget.onSubmit(_titleController.text, _category);
    if (!mounted) return;

    if (error == null) {
      Navigator.of(context).pop(true);
      return;
    }

    setState(() {
      _isSubmitting = false;
      _errorMessage = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.playlist_add_rounded, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          const Text('Tugas baru'),
        ],
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              key: const Key('task-title-field'),
              controller: _titleController,
              autofocus: true,
              maxLines: 2,
              minLines: 1,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Judul tugas',
                hintText: 'Contoh: Uji validasi judul kosong',
                border: OutlineInputBorder(),
              ),
              validator: (value) => validateTaskTitle(value ?? ''),
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 18),
            Text(
              'Kategori',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final category in TaskCategory.values)
                  ChoiceChip(
                    key: Key('task-category-${category.name}'),
                    label: Text(category.label),
                    selected: _category == category,
                    onSelected: _isSubmitting
                        ? null
                        : (_) => setState(() => _category = category),
                  ),
              ],
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 16),
              Container(
                key: const Key('dialog-error'),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _errorMessage!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onErrorContainer,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const Key('cancel-task-button'),
          onPressed: _isSubmitting
              ? null
              : () => Navigator.of(context).pop(false),
          child: const Text('Batal'),
        ),
        FilledButton(
          key: const Key('save-task-button'),
          onPressed: _isSubmitting ? null : _submit,
          child: _isSubmitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Simpan'),
        ),
      ],
    );
  }
}
