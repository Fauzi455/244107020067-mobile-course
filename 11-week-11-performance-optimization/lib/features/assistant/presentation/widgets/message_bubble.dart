// BUBBLE pesan chat (presentation murni).
//
// Tidak tahu provider/HTTP. Menerima entity dan menampilkan sumber jawaban
// (Gemini, cache, atau mode lokal) supaya pengguna tidak salah mengira.

import 'package:material_ui/material_ui.dart';

import '../../../../core/format.dart';
import '../../domain/entities/assistant_message.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.message});

  final AssistantMessage message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUser = message.isUser;

    // Minggu 11: setiap bubble diisolasi repaint-nya, sehingga pesan baru
    // tidak memaksa seluruh daftar chat digambar ulang.
    return RepaintBoundary(
      child: Align(
        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          constraints: const BoxConstraints(maxWidth: 310),
          decoration: BoxDecoration(
            color: isUser
                ? theme.colorScheme.primaryContainer
                : theme.colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(isUser ? 18 : 4),
              bottomRight: Radius.circular(isUser ? 4 : 18),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message.text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isUser
                      ? theme.colorScheme.onPrimaryContainer
                      : theme.colorScheme.onSurface,
                  height: 1.35,
                ),
              ),
              if (!isUser && message.source != null) ...[
                const SizedBox(height: 8),
                _SourceLabel(source: message.source!),
              ],
              if (message.note != null && message.note!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  message.note!,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
              const SizedBox(height: 4),
              Text(
                formatClock(message.createdAt),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SourceLabel extends StatelessWidget {
  const _SourceLabel({required this.source});

  final AssistantReplySource source;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (icon, label, color) = switch (source) {
      AssistantReplySource.gemini => (
        Icons.auto_awesome,
        'Gemini',
        theme.colorScheme.primary,
      ),
      AssistantReplySource.cache => (
        Icons.bolt_outlined,
        'Cache sesi',
        theme.colorScheme.tertiary,
      ),
      AssistantReplySource.localFallback => (
        Icons.offline_bolt_outlined,
        'Mode lokal',
        theme.colorScheme.error,
      ),
    };

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
