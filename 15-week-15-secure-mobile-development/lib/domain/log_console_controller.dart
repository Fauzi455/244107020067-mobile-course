import 'package:flutter/foundation.dart';

import '../core/log_redactor.dart';
import '../core/safe_log.dart';
import '../data/demo_log_samples.dart';

/// Mengatur alur demo redaksi log: muat contoh, redaksi, dan bersihkan.
class LogConsoleController extends ChangeNotifier {
  LogConsoleController({SafeLog? safeLog}) : _safeLog = safeLog ?? SafeLog();

  final SafeLog _safeLog;
  bool _sampleLoaded = false;
  RedactionResult? _result;

  bool get sampleLoaded => _sampleLoaded;

  RedactionResult? get result => _result;

  bool get hasRedaction => _result != null;

  String get rawSample => DemoLogSamples.raw;

  List<SafeLogEntry> get audit => _safeLog.entries;

  void loadSample() {
    _sampleLoaded = true;
    _result = null;
    notifyListeners();
  }

  void redactSample() {
    _sampleLoaded = true;
    final redaction = LogRedactor.redactWithCount(DemoLogSamples.raw);
    _result = redaction;
    _safeLog.write(
      'INFO',
      'Contoh log sintetis diredaksi: ${redaction.count} nilai disamarkan',
    );
    notifyListeners();
  }

  void clear() {
    _sampleLoaded = false;
    _result = null;
    _safeLog.clear();
    notifyListeners();
  }
}
