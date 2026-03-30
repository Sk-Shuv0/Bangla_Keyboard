import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../services/api_service.dart';

/// ভুল বানানের তথ্য
class SpellError {
  final int start;
  final int end;
  final List<String> suggestions;
  SpellError(this.start, this.end, this.suggestions);
}

/// রিয়েল-টাইম বানান চেকার — লাল আন্ডারলাইন সহ
class SpellCheckController extends ChangeNotifier {
  final ApiService apiService;
  final TextEditingController textController;

  List<SpellError> errors = [];
  Timer? _debounce;
  bool isChecking = false;

  SpellCheckController({
    required this.apiService,
    required this.textController,
  });

  void onTextChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () => _checkAll(text));
  }

  Future<void> _checkAll(String text) async {
    if (text.trim().isEmpty) {
      errors = [];
      notifyListeners();
      return;
    }

    isChecking = true;
    notifyListeners();

    final newErrors = <SpellError>[];

    // প্রতিটা শব্দ আলাদাভাবে চেক করো
    final pattern = RegExp(r'[\u0980-\u09FF]+'); // বাংলা অক্ষর
    final matches = pattern.allMatches(text);

    for (final match in matches) {
      final word = match.group(0)!;
      if (word.length < 2) continue;
      try {
        final result = await apiService.spellSuggest(word);
        if (result['correct'] == false) {
          newErrors.add(SpellError(
            match.start,
            match.end,
            List<String>.from(result['suggestions'] ?? []),
          ));
        }
      } catch (_) {}
    }

    errors = newErrors;
    isChecking = false;
    notifyListeners();
  }

  /// কার্সর পজিশনে কোনো ভুল আছে কিনা খোঁজো
  SpellError? errorAtPosition(int pos) {
    for (final e in errors) {
      if (pos >= e.start && pos <= e.end) return e;
    }
    return null;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}

/// লাল ঢেউ আন্ডারলাইন আঁকার CustomPainter
class SpellUnderlinePainter extends CustomPainter {
  final TextEditingController controller;
  final List<SpellError> errors;
  final TextStyle textStyle;
  final double lineHeight;

  SpellUnderlinePainter({
    required this.controller,
    required this.errors,
    required this.textStyle,
    this.lineHeight = 1.6,
  }) : super(repaint: controller);

  @override
  void paint(Canvas canvas, Size size) {
    if (errors.isEmpty) return;

    final text = controller.text;
    if (text.isEmpty) return;

    final paint = Paint()
      ..color = Colors.red
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    for (final error in errors) {
      if (error.end > text.length) continue;

      // TextPainter দিয়ে অক্ষরের পজিশন বের করো
      final tp = TextPainter(
        text: TextSpan(text: text, style: textStyle),
        textDirection: ui.TextDirection.ltr,
      );
      tp.layout(maxWidth: size.width - 32); // contentPadding বাদ দিয়ে

      final startOffset = tp.getOffsetForCaret(
        TextPosition(offset: error.start),
        Rect.zero,
      );
      final endOffset = tp.getOffsetForCaret(
        TextPosition(offset: error.end),
        Rect.zero,
      );

      final y = startOffset.dy + tp.preferredLineHeight + 16; // padding
      final x1 = startOffset.dx + 16;
      final x2 = endOffset.dx + 16;

      // ঢেউ (squiggly) আন্ডারলাইন আঁকো
      _drawSquiggly(canvas, paint, x1, x2, y);
    }
  }

  void _drawSquiggly(Canvas canvas, Paint paint, double x1, double x2, double y) {
    const waveWidth = 4.0;
    const waveHeight = 2.0;
    final path = Path();
    path.moveTo(x1, y);

    double x = x1;
    bool up = true;
    while (x < x2) {
      final nextX = (x + waveWidth).clamp(x1, x2);
      path.quadraticBezierTo(
        x + waveWidth / 2,
        y + (up ? -waveHeight : waveHeight),
        nextX,
        y,
      );
      x = nextX;
      up = !up;
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(SpellUnderlinePainter old) =>
      old.errors != errors || old.controller.text != controller.text;
}
