// BOTTOM SHEET pengaturan API key + simulasi mode lokal.
//
// Kunci hanya ditulis ke secure storage. Field selalu kosong saat dibuka dan
// tidak pernah menampilkan kembali kunci yang tersimpan.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/assistant_providers.dart';

Future<bool?> showApiKeySheet(BuildContext context) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const ApiKeySheet(),
  );
}

class ApiKeySheet extends ConsumerStatefulWidget {
  const ApiKeySheet({super.key});

  @override
  ConsumerState<ApiKeySheet> createState() => _ApiKeySheetState();
}

class _ApiKeySheetState extends ConsumerState<ApiKeySheet> {
  final TextEditingController _controller = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final value = _controller.text.trim();
    if (value.isEmpty) {
      _toast('API key tidak boleh kosong.');
      return;
    }
    setState(() => _busy = true);
    final error = await ref.read(assistantProvider.notifier).saveApiKey(value);
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      _toast(error);
      return;
    }
    Navigator.of(context).pop(true);
  }

  Future<void> _clear() async {
    setState(() => _busy = true);
    final error = await ref.read(assistantProvider.notifier).clearApiKey();
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      _toast(error);
      return;
    }
    Navigator.of(context).pop(true);
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final configured = ref.watch(assistantKeyStatusProvider).value ?? false;
    final forceLocal = ref.watch(forceLocalProvider);

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 8,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('API Key Gemini', style: theme.textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(
              configured
                  ? 'Kunci sudah tersimpan di secure storage. Masukkan kunci '
                        'baru hanya bila ingin menggantinya.'
                  : 'Belum ada kunci tersimpan. Tanpa kunci, aplikasi memakai '
                        'mode lokal dan tidak mengirim data ke internet.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            TextField(
              key: const Key('api-key-field'),
              controller: _controller,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              decoration: const InputDecoration(
                labelText: 'API key',
                hintText: 'Tempel kunci dari Google AI Studio',
                prefixIcon: Icon(Icons.vpn_key_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Kunci disimpan lewat flutter_secure_storage. Untuk produksi, '
              'letakkan kunci di backend proxy, bukan di aplikasi klien.',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (configured)
                  TextButton.icon(
                    key: const Key('api-key-clear'),
                    onPressed: _busy ? null : _clear,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Hapus kunci'),
                  ),
                const Spacer(),
                FilledButton.icon(
                  key: const Key('api-key-save'),
                  onPressed: _busy ? null : _save,
                  icon: _busy
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.lock_outline),
                  label: const Text('Simpan'),
                ),
              ],
            ),
            const Divider(height: 28),
            SwitchListTile(
              key: const Key('force-local-switch'),
              contentPadding: EdgeInsets.zero,
              value: forceLocal,
              onChanged: (value) =>
                  ref.read(forceLocalProvider.notifier).set(value),
              title: const Text('Paksa mode lokal'),
              subtitle: const Text(
                'Simulasi offline untuk demo: tidak ada request ke Gemini.',
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Privasi: jangan pernah menempelkan NIK, nomor HP, alamat, email, '
              'password, atau OTP ke kolom chat.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
