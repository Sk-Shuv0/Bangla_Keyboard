import 'package:flutter/foundation.dart';

/// তিনটা ইনপুট মোড
enum InputMode {
  avro,    // ইংরেজি → বাংলা (ফোনেটিক)
  bijoy,   // বিজয় কিবোর্ড লেআউট → ইউনিকোড বাংলা
  unicode, // সরাসরি বাংলা ইউনিকোড টাইপ
}

class InputService extends ChangeNotifier {
  InputMode _mode = InputMode.unicode;

  InputMode get mode => _mode;

  String get modeLabel {
    switch (_mode) {
      case InputMode.avro:    return 'অভ্রো';
      case InputMode.bijoy:   return 'বিজয়';
      case InputMode.unicode: return 'ইউনিকোড';
    }
  }

  String get modeHint {
    switch (_mode) {
      case InputMode.avro:    return 'ইংরেজিতে টাইপ করুন → বাংলায় রূপান্তর হবে';
      case InputMode.bijoy:   return 'বিজয় লেআউটে টাইপ করুন → ইউনিকোডে রূপান্তর হবে';
      case InputMode.unicode: return 'সরাসরি বাংলা টাইপ করুন';
    }
  }

  void setMode(InputMode m) {
    _mode = m;
    notifyListeners();
  }

  /// মূল রূপান্তর ফাংশন
  String convert(String input) {
    if (input.isEmpty) return input;
    switch (_mode) {
      case InputMode.avro:    return _avroConvert(input);
      case InputMode.bijoy:   return _bijoyConvert(input);
      case InputMode.unicode: return input; // কোনো রূপান্তর নেই
    }
  }

  // ══════════════════════════════════════════════════════════════
  // অভ্রো ফোনেটিক
  // ══════════════════════════════════════════════════════════════
  String _avroConvert(String input) {
    // দীর্ঘ pattern আগে match করতে হবে
    final sorted = _avroRules.entries.toList()
      ..sort((a, b) => b.key.length.compareTo(a.key.length));

    String result = input;
    for (final e in sorted) {
      result = result.replaceAll(e.key, e.value);
    }
    return result;
  }

  static const Map<String, String> _avroRules = {
    // যুক্তাক্ষর / দীর্ঘ pattern আগে
    'kkhya': 'ক্ষ', 'shwa': 'শ্ব', 'stha': 'স্থ', 'ntta': 'ণ্ট',
    'ngk':  'ঙ্ক', 'ngg':  'ঙ্গ',
    'OI': 'ৈ', 'OU': 'ৌ', 'AA': 'আ', 'II': 'ঈ', 'UU': 'ঊ',
    // দ্বিত্ব ব্যঞ্জন
    'kh': 'খ', 'gh': 'ঘ', 'ng': 'ঙ',
    'ch': 'চ', 'Ch': 'ছ', 'jh': 'ঝ',
    'Th': 'ঠ', 'Dh': 'ঢ', 'Nh': 'ণ',
    'th': 'থ', 'dh': 'ধ', 'nh': 'ন',
    'ph': 'ফ', 'bh': 'ভ',
    'sh': 'শ', 'Sh': 'ষ',
    'rr': 'ড়', 'Rr': 'ঢ়',
    // স্বরবর্ণ
    'a': 'া', 'A': 'আ',
    'i': 'ি', 'I': 'ী',
    'u': 'ু', 'U': 'ূ',
    'e': 'ে', 'E': 'এ',
    'o': 'ো', 'O': 'ও',
    'oi': 'ৈ', 'ou': 'ৌ',
    // ব্যঞ্জনবর্ণ
    'k': 'ক', 'K': 'ক',
    'g': 'গ', 'G': 'গ',
    'c': 'ক', 'j': 'জ', 'J': 'জ',
    'T': 'ট', 'D': 'ড', 'N': 'ণ',
    't': 'ত', 'd': 'দ', 'n': 'ন',
    'p': 'প', 'f': 'ফ',
    'b': 'ব', 'B': 'ব',
    'm': 'ম', 'M': 'ম',
    'z': 'য', 'Z': 'য',
    'y': 'য', 'Y': 'য',
    'r': 'র', 'R': 'ড়',
    'l': 'ল', 'L': 'ল',
    'w': 'ও', 'v': 'ভ', 'V': 'ভ',
    's': 'স', 'S': 'স',
    'h': 'হ', 'H': 'হ',
    'x': 'ক্স', 'q': 'ক',
    // বিরাম
    ',,': '্', '.': '।', '..': '॥',
  };

  // ══════════════════════════════════════════════════════════════
  // বিজয় → ইউনিকোড
  // বিজয় কিবোর্ডে ASCII কোড ব্যবহার হয়, সেগুলো ইউনিকোডে রূপান্তর
  // ══════════════════════════════════════════════════════════════
  String _bijoyConvert(String input) {
    final buffer = StringBuffer();
    for (int i = 0; i < input.length; i++) {
      final ch = input[i];
      buffer.write(_bijoyMap[ch] ?? ch);
    }
    // হসন্ত যুক্তাক্ষর ঠিক করো
    return _fixBijoyConjuncts(buffer.toString());
  }

  /// বিজয় ASCII → ইউনিকোড বাংলা ম্যাপিং
  /// (বিজয় ৫২ স্ট্যান্ডার্ড অনুযায়ী)
  static const Map<String, String> _bijoyMap = {
    // স্বরবর্ণ (স্বাধীন)
    'A': 'অ', 'Av': 'আ', 'B': 'ই', 'C': 'ঈ',
    'D': 'উ', 'E': 'ঊ', 'F': 'ঋ',
    'G': 'এ', 'H': 'ঐ', 'I': 'ও', 'J': 'ঔ',
    // কার (আশ্রিত স্বর)
    'v': 'া', 'w': 'ি', 'x': 'ী',
    'y': 'ু', 'z': 'ূ', '{': 'ৃ',
    '~': 'ে', '|': 'ৈ', '}': 'ো', '`': 'ৌ',
    // ব্যঞ্জনবর্ণ
    'K': 'ক', 'L': 'খ', 'M': 'গ', 'N': 'ঘ', 'O': 'ঙ',
    'P': 'চ', 'Q': 'ছ', 'R': 'জ', 'S': 'ঝ', 'T': 'ঞ',
    'U': 'ট', 'V': 'ঠ', 'W': 'ড', 'X': 'ঢ', 'Y': 'ণ',
    'Z': 'ত', '_': 'থ', '!': 'দ', '@': 'ধ', '#': 'ন',
    '\$': 'প', '%': 'ফ', '^': 'ব', '&': 'ভ', '*': 'ম',
    '(': 'য', ')': 'র', '+': 'ল', ',': 'শ', '<': 'ষ',
    '.': 'স', '>': 'হ',
    // বিশেষ চিহ্ন
    'q': 'ঁ', '0': '০', '1': '১', '2': '২',
    '3': '৩', '4': '৪', '5': '৫', '6': '৬',
    '7': '৭', '8': '৮', '9': '৯',
    // হসন্ত
    'g': '্',
    // দাঁড়ি
    '/': '।',
  };

  String _fixBijoyConjuncts(String text) {
    // বিজয়তে রেফ (র্) আলাদাভাবে লেখা হয়, ইউনিকোডে ঠিক করা দরকার
    return text
        .replaceAll('র্', 'র্')   // normalize ref
        .replaceAll('  ', ' ');   // double space fix
  }

  // ══════════════════════════════════════════════════════════════
  // ইউনিকোড হেল্পার — বাংলা অক্ষর চেক
  // ══════════════════════════════════════════════════════════════
  static bool isBanglaChar(String ch) {
    if (ch.isEmpty) return false;
    final code = ch.codeUnitAt(0);
    return code >= 0x0980 && code <= 0x09FF;
  }

  static bool isEnglishChar(String ch) {
    if (ch.isEmpty) return false;
    final code = ch.codeUnitAt(0);
    return (code >= 65 && code <= 90) || (code >= 97 && code <= 122);
  }

  /// ইউনিকোড বাংলা নম্বরে রূপান্তর
  static String toUnicodeBanglaNumbers(String text) {
    const en = '0123456789';
    const bn = '০১২৩৪৫৬৭৮৯';
    String result = text;
    for (int i = 0; i < en.length; i++) {
      result = result.replaceAll(en[i], bn[i]);
    }
    return result;
  }

  /// ইংরেজি নম্বরে রূপান্তর
  static String toEnglishNumbers(String text) {
    const bn = '০১২৩৪৫৬৭৮৯';
    const en = '0123456789';
    String result = text;
    for (int i = 0; i < bn.length; i++) {
      result = result.replaceAll(bn[i], en[i]);
    }
    return result;
  }
}
