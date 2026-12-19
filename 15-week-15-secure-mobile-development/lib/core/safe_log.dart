import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

import 'log_redactor.dart';

/// Satu entri log yang sudah melewati [LogRedactor].
class SafeLogEntry {
  const SafeLogEntry({
    required this.at,
    required this.level,
    required this.message,
    required this.redactions,
  });

  final DateTime at;
  final String level;
  final String message;
  final int redactions;

  String get timeLabel {
    final hh = at.hour.toString().padLeft(2, '0');
    final mm = at.minute.toString().padLeft(2, '0');
    final ss = at.second.toString().padLeft(2, '0');
    return '$hh:$mm:$ss';
  }
}

/// Buffer log di memori yang selalu meredaksi pesan sebelum disimpan.
///
/// Pada build release (`kDebugMode == false`) tidak ada yang dikirim ke log
/// sistem. Pada mode debug, hanya teks yang sudah diredaksi yang dicetak.
class SafeLog {
  SafeLog({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  final List<SafeLogEntry> _entries = <SafeLogEntry>[];

  List<SafeLogEntry> get entries => List<SafeLogEntry>.unmodifiable(_entries);

  SafeLogEntry write(String level, String message) {
    final result = LogRedactor.redactWithCount(message);
    final entry = SafeLogEntry(
      at: _clock(),
      level: level,
      message: result.text,
      redactions: result.count,
    );
    _entries.insert(0, entry);
    if (kDebugMode) {
      developer.log(result.text, name: 'amanah.${level.toLowerCase()}');
    }
    return entry;
  }

  void clear() => _entries.clear();
}
