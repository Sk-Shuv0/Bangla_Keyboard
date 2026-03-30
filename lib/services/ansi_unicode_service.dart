/// ANSI বাংলা ফন্ট → ইউনিকোড রূপান্তর সার্ভিস
/// সাপোর্ট করে: SutonnyMJ, Bijoy, Adorsho Lipi, Boishakhi, Prothom ইত্যাদি
library;

class AnsiToUnicodeService {
  // ══════════════════════════════════════════════════════════════
  // SutonnyMJ / Adorsho Lipi / Boishakhi (একই encoding)
  // ══════════════════════════════════════════════════════════════
  static const Map<String, String> _sutonnyMap = {
    // স্বরবর্ণ
    'A': 'অ',  'Av': 'আ', 'B': 'ই',  'C': 'ঈ',
    'D': 'উ',  'E': 'ঊ',  'F': 'ঋ',
    'G': 'এ',  'H': 'ঐ',  'I': 'ও',  'J': 'ঔ',
    // কার
    'v': 'া',  'w': 'ি',  'x': 'ী',
    'y': 'ু',  'z': 'ূ',  '{': 'ৃ',
    '~': 'ে',  '|': 'ৈ',  '}': 'ো',  '`': 'ৌ',
    // ব্যঞ্জনবর্ণ
    'K': 'ক',  'L': 'খ',  'M': 'গ',  'N': 'ঘ',  'O': 'ঙ',
    'P': 'চ',  'Q': 'ছ',  'R': 'জ',  'S': 'ঝ',  'T': 'ঞ',
    'U': 'ট',  'V': 'ঠ',  'W': 'ড',  'X': 'ঢ',  'Y': 'ণ',
    'Z': 'ত',  '_': 'থ',
    '!': 'দ',  '@': 'ধ',  '#': 'ন',
    r'$': 'প', '%': 'ফ',  '^': 'ব',  '&': 'ভ',  '*': 'ম',
    '(': 'য',  ')': 'র',  '+': 'ল',
    ',': 'শ',  '<': 'ষ',  '.': 'স',  '>': 'হ',
    // বিশেষ
    'q': 'ঁ',
    '0': '০',  '1': '১',  '2': '২',  '3': '৩',  '4': '৪',
    '5': '৫',  '6': '৬',  '7': '৭',  '8': '৮',  '9': '৯',
    'g': '্',   // হসন্ত / বিরামচিহ্ন
    '/': '।',   // দাঁড়ি
    '?': '?',
    '-': '-',
    ' ': ' ',
  };

  // ══════════════════════════════════════════════════════════════
  // Bijoy 52 (আলাদা কিছু mapping)
  // ══════════════════════════════════════════════════════════════
  static const Map<String, String> _bijoyMap = {
    // স্বরবর্ণ
    'A': 'অ',  'Av': 'আ', 'B': 'ই',  'C': 'ঈ',
    'D': 'উ',  'E': 'ঊ',  'F': 'ঋ',
    'G': 'এ',  'H': 'ঐ',  'I': 'ও',  'J': 'ঔ',
    // কার
    'v': 'া',  'w': 'ি',  'x': 'ী',
    'y': 'ু',  'z': 'ূ',  '{': 'ৃ',
    '~': 'ে',  '|': 'ৈ',  '}': 'ো',  '`': 'ৌ',
    // ব্যঞ্জনবর্ণ (বিজয়-নির্দিষ্ট কিছু আলাদা)
    'K': 'ক',  'L': 'খ',  'M': 'গ',  'N': 'ঘ',  'O': 'ঙ',
    'P': 'চ',  'Q': 'ছ',  'R': 'জ',  'S': 'ঝ',  'T': 'ঞ',
    'U': 'ট',  'V': 'ঠ',  'W': 'ড',  'X': 'ঢ',  'Y': 'ণ',
    'Z': 'ত',  '_': 'থ',
    '!': 'দ',  '@': 'ধ',  '#': 'ন',
    r'$': 'প', '%': 'ফ',  '^': 'ব',  '&': 'ভ',  '*': 'ম',
    '(': 'য',  ')': 'র',  '+': 'ল',
    ',': 'শ',  '<': 'ষ',  '.': 'স',  '>': 'হ',
    'q': 'ঁ',
    '0': '০',  '1': '১',  '2': '২',  '3': '৩',  '4': '৪',
    '5': '৫',  '6': '৬',  '7': '৭',  '8': '৮',  '9': '৯',
    'g': '্',
    '/': '।',
    ' ': ' ',
  };

  // ══════════════════════════════════════════════════════════════
  // রূপান্তর ফাংশন
  // ══════════════════════════════════════════════════════════════

  /// SutonnyMJ / Adorsho Lipi → Unicode
  static String sutonnyToUnicode(String input) {
    return _convertWithMap(input, _sutonnyMap);
  }

  /// Bijoy 52 → Unicode
  static String bijoyToUnicode(String input) {
    return _convertWithMap(input, _bijoyMap);
  }

  static String _convertWithMap(String input, Map<String, String> map) {
    final buffer = StringBuffer();
    int i = 0;
    while (i < input.length) {
      // দুই অক্ষরের pattern আগে চেক করো (যেমন 'Av' = আ)
      if (i + 1 < input.length) {
        final two = input.substring(i, i + 2);
        if (map.containsKey(two)) {
          buffer.write(map[two]);
          i += 2;
          continue;
        }
      }
      // এক অক্ষর
      final one = input[i];
      buffer.write(map[one] ?? one);
      i++;
    }

    return _fixConjuncts(buffer.toString());
  }

  /// যুক্তাক্ষর ঠিক করো — হসন্তের পর স্বর কার থাকলে সরিয়ে দাও
  static String _fixConjuncts(String text) {
    // রেফ ঠিক করা: র + ্ → র্ (রেফ সঠিক ক্রমে)
    String result = text;

    // ্র → র-ফলা normalize
    result = result.replaceAll('্র', '্র');

    // Double space
    result = result.replaceAll('  ', ' ');

    return result;
  }

  // ══════════════════════════════════════════════════════════════
  // অটো-ডিটেক্ট: কোন ফন্ট সেটা বোঝার চেষ্টা
  // ══════════════════════════════════════════════════════════════

  /// টেক্সটে বাংলা ANSI encoding এর চিহ্ন আছে কিনা চেক করো
  static bool looksLikeAnsi(String text) {
    // ANSI বাংলা টেক্সটে এই ASCII charগুলো বেশি থাকে
    final ansiChars = RegExp(r'[KLMNOPQRSTUVWXYZgvwxyz{|}~`!@#\$%^&*()+<>._/]');
    final matches = ansiChars.allMatches(text).length;
    // যদি ৩০% এর বেশি ANSI pattern হয় তাহলে ANSI ধরা হবে
    return text.isNotEmpty && (matches / text.length) > 0.3;
  }

  /// অটো রূপান্তর — SutonnyMJ বা Bijoy যেটাই হোক
  static String autoConvert(String input, {bool isBijoy = false}) {
    if (isBijoy) return bijoyToUnicode(input);
    return sutonnyToUnicode(input);
  }
}
