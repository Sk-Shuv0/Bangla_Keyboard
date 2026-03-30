import 'package:flutter/foundation.dart';

/// Avro phonetic transliteration — English → Bangla
class AvroService extends ChangeNotifier {
  bool _avroMode = false;
  String _buffer = '';

  bool get avroMode => _avroMode;

  void toggleAvroMode() {
    _avroMode = !_avroMode;
    _buffer = '';
    notifyListeners();
  }

  /// Convert a full English string to Bangla using Avro rules.
  String convert(String input) {
    if (input.isEmpty) return '';
    String result = input;

    // Apply rules longest-match first
    for (final entry in _rules.entries.toList()
      ..sort((a, b) => b.key.length.compareTo(a.key.length))) {
      result = result.replaceAll(entry.key, entry.value);
    }
    return result;
  }

  // ── Avro phonetic mapping ─────────────────────────────────────────
  // Vowels
  static const Map<String, String> _rules = {
    // Vowels (standalone)
    'OI': 'ৈ', 'OU': 'ৌ', 'AA': 'আ', 'II': 'ঈ', 'UU': 'ঊ',
    'A': 'আ', 'a': 'া', 'i': 'ি', 'I': 'ী', 'u': 'ু', 'U': 'ূ',
    'e': 'ে', 'o': 'ো', 'E': 'এ', 'O': 'ও',

    // Hasanta
    ',,': '্',

    // Consonants
    'kh': 'খ', 'gh': 'ঘ', 'ch': 'চ', 'jh': 'ঝ', 'Th': 'ঠ', 'Dh': 'ঢ',
    'th': 'থ', 'dh': 'ধ', 'ph': 'ফ', 'bh': 'ভ', 'sh': 'শ', 'Sh': 'ষ',

    'k': 'ক', 'K': 'ক', 'g': 'গ', 'G': 'গ',
    'c': 'ক', 'j': 'জ', 'J': 'জ',
    'T': 'ট', 'D': 'ড', 'N': 'ণ',
    't': 'ত', 'd': 'দ', 'n': 'ন',
    'p': 'প', 'f': 'ফ', 'b': 'ব', 'B': 'ব',
    'm': 'ম', 'M': 'ম',
    'z': 'য', 'Z': 'য', 'y': 'য', 'Y': 'য',
    'r': 'র', 'R': 'ড়', 'l': 'ল', 'L': 'ল',
    'w': 'ও', 'v': 'ভ', 'V': 'ভ',
    's': 'স', 'S': 'স', 'h': 'হ', 'H': 'হ',
    'x': 'ক্স', 'q': 'ক',

    // Hasanta after consonant
    '্': '্',

    // Punctuation
    '.': '।',
  };
}
