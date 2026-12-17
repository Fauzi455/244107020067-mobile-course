// HALAMAN Asisten Kampus (Minggu 10).
//
// UI hanya membaca state dan memanggil notifier. Tidak ada HTTP, API key, atau
// parsing JSON di file ini. Pengaturan kunci ada di bottom sheet.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/assistant_providers.dart';
import '../widgets/api_key_sheet.dart';
import '../widgets/message_bubble.dart';

class AssistantPage extends ConsumerStatefulWidget {
  const AssistantPage({super.key});

  @override
  ConsumerState<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends ConsumerState<AssistantPage> {
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();

  static const List<String> _suggestions = [
    'Apa itu Clean Architecture?',
    'Tips belajar efisien',
    'Buat ringkasan catatan',
  ];

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _sendText(String raw) async {
    if (raw.trim().isEmpty) return;
    FocusScope.of(context).unfocus();

    final feedback = await ref.read(assistantProvider.notifier).send(raw);
    if (!mounted) return;

    if (feedback.blockedMessage != null) {
      await _showBlocked(feedback.title, feedback.blockedMessage!);
      return;
    }

    if (feedback.accepted) {
      _input.clear();
      if (feedback.error != null) {
        _toast(feedback.error!);
      }
      _scrollToBottom();
    }
  }

  Future<void> _showBlocked(String title, String message) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const Key('privacy-dialog'),
        icon: const Icon(Icons.privacy_tip_outlined),
        title: Text(title),
        content: Text(message),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }

  Future<void> _openKeySheet() async {
    final changed = await showApiKeySheet(context);
    if (changed == true && mounted) {
      _toast('Pengaturan API key diperbarui.');
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(assistantProvider);
    final configured = ref.watch(assistantKeyStatusProvider).value ?? false;
    final forced = ref.watch(forceLocalProvider);

    ref.listen<AssistantState>(assistantProvider, (previous, next) {
      if (previous?.messages.length != next.messages.length ||
          previous?.isSending != next.isSending) {
        _scrollToBottom();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Asisten Kampus'),
            Text(
              forced
                  ? 'Mode lokal dipaksa'
                  : configured
                  ? 'Gemini + fallback lokal'
                  : 'Demo lokal tanpa API key',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            key: const Key('assistant-key-settings'),
            tooltip: 'API key & mode',
            onPressed: _openKeySheet,
            icon: const Icon(Icons.key_outlined),
          ),
          PopupMenuButton<String>(
            key: const Key('assistant-menu'),
            tooltip: 'Opsi lain',
            onSelected: (value) {
              if (value == 'clear') {
                ref.read(assistantProvider.notifier).clearChat();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'clear',
                child: Row(
                  children: [
                    Icon(Icons.delete_sweep_outlined),
                    SizedBox(width: 8),
                    Text('Bersihkan percakapan'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          _ModeBanner(
            configured: configured,
            forced: forced,
            onConfigure: _openKeySheet,
          ),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              itemCount: state.messages.length + (state.isSending ? 1 : 0),
              itemBuilder: (context, index) {
                if (index >= state.messages.length) {
                  return const _TypingBubble();
                }
                return MessageBubble(message: state.messages[index]);
              },
            ),
          ),
          if (state.notice != null) _NoticeBar(message: state.notice!),
          if (state.messages.length <= 1 && !state.isSending)
            _SuggestionRow(suggestions: _suggestions, onSelected: _sendText),
          _Composer(
            controller: _input,
            enabled: !state.isSending,
            onSend: () => _sendText(_input.text),
          ),
        ],
      ),
    );
  }
}

class _ModeBanner extends StatelessWidget {
  const _ModeBanner({
    required this.configured,
    required this.forced,
    required this.onConfigure,
  });

  final bool configured;
  final bool forced;
  final VoidCallback onConfigure;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (icon, title, detail, color) = forced
        ? (
            Icons.wifi_off,
            'Mode lokal dipaksa',
            'Demo offline: tidak ada data dikirim ke AI API.',
            theme.colorScheme.tertiary,
          )
        : configured
        ? (
            Icons.lock_outline,
            'Kunci API tersimpan',
            'Pertanyaan dikirim ke Gemini. Jawaban bisa tidak akurat.',
            theme.colorScheme.primary,
          )
        : (
            Icons.science_outlined,
            'Mode demo lokal',
            'API key belum diatur. Jawaban berasal dari aturan lokal.',
            theme.colorScheme.error,
          );

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(detail, style: theme.textTheme.labelSmall),
              ],
            ),
          ),
          TextButton(
            key: const Key('assistant-banner-configure'),
            onPressed: onConfigure,
            child: const Text('Atur'),
          ),
        ],
      ),
    );
  }
}

class _SuggestionRow extends StatelessWidget {
  const _SuggestionRow({required this.suggestions, required this.onSelected});

  final List<String> suggestions;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        scrollDirection: Axis.horizontal,
        itemCount: suggestions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) => ActionChip(
          key: Key('assistant-suggestion-$index'),
          avatar: const Icon(Icons.auto_awesome, size: 16),
          label: Text(suggestions[index]),
          onPressed: () => onSelected(suggestions[index]),
        ),
      ),
    );
  }
}

class _NoticeBar extends StatelessWidget {
  const _NoticeBar({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 4),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            size: 18,
            color: theme.colorScheme.onErrorContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onErrorContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 8),
            Text('Asisten sedang menulis...', style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.enabled,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool enabled;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  key: const Key('assistant-input'),
                  controller: controller,
                  enabled: enabled,
                  minLines: 1,
                  maxLines: 3,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => onSend(),
                  decoration: InputDecoration(
                    hintText: 'Tanyakan sesuatu...',
                    filled: true,
                    fillColor: theme.colorScheme.surfaceContainerHighest,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                key: const Key('assistant-send'),
                tooltip: 'Kirim',
                onPressed: enabled ? onSend : null,
                icon: const Icon(Icons.send),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Jangan kirim NIK, nomor HP, alamat, email, password, atau OTP.',
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
      ),
    );
  }
}
