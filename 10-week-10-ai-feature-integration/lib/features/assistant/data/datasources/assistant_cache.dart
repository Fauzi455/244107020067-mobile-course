// CACHE JAWABAN (data layer) - mitigasi biaya request berulang.
//
// Cache disimpan di memori selama sesi. Pertanyaan yang sama (setelah
// di-trim dan di-lowercase) tidak mengirim request kedua ke Gemini.

import 'dart:collection';

class AssistantCache {
  AssistantCache({this.capacity = 10}) : assert(capacity > 0);

  final int capacity;
  final LinkedHashMap<String, String> _items = LinkedHashMap<String, String>();

  int get length => _items.length;

  String? get(String question) {
    final key = _normalize(question);
    final value = _items.remove(key);
    if (value == null) return null;
    _items[key] = value; // sentuh agar menjadi item terbaru (LRU sederhana)
    return value;
  }

  void put(String question, String answer) {
    final key = _normalize(question);
    _items.remove(key);
    _items[key] = answer;
    while (_items.length > capacity) {
      _items.remove(_items.keys.first);
    }
  }

  void clear() => _items.clear();

  String _normalize(String value) => value.trim().toLowerCase();
}
