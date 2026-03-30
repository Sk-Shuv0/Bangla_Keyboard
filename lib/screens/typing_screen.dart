import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../services/api_service.dart';
import '../services/input_service.dart';
import '../widgets/spell_check_painter.dart';

class TypingScreen extends StatefulWidget {
  const TypingScreen({super.key});

  @override
  State<TypingScreen> createState() => _TypingScreenState();
}

class _TypingScreenState extends State<TypingScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  late SpellCheckController _spellChecker;
  bool _showCopied = false;
  bool _banglaNumbers = false;
  bool _spellEnabled = true;

  // সাজেশন popup
  SpellError? _activeError;
  Offset _popupOffset = Offset.zero;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _spellChecker = SpellCheckController(
        apiService: context.read<ApiService>(),
        textController: _controller,
      );
      _spellChecker.addListener(() => setState(() {}));
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _spellChecker.dispose();
    super.dispose();
  }

  void _onTextChanged(String text) {
    final input = context.read<InputService>();

    // অভ্রো / বিজয় রূপান্তর
    if (input.mode == InputMode.avro || input.mode == InputMode.bijoy) {
      final words = text.split(' ');
      final currentWord = words.isNotEmpty ? words.last : '';
      if (currentWord.isNotEmpty) {
        final converted = input.convert(currentWord);
        if (converted != currentWord) {
          final prefix = words.length > 1
              ? words.sublist(0, words.length - 1).join(' ') + ' '
              : '';
          _controller.value = TextEditingValue(
            text: prefix + converted,
            selection: TextSelection.collapsed(offset: (prefix + converted).length),
          );
          // রূপান্তরিত টেক্সট দিয়ে বানান চেক করো
          if (_spellEnabled) _spellChecker.onTextChanged(prefix + converted);
          return;
        }
      }
    }

    // বাংলা নম্বর রূপান্তর
    if (_banglaNumbers) {
      final converted = InputService.toUnicodeBanglaNumbers(text);
      if (converted != text) {
        _controller.value = TextEditingValue(
          text: converted,
          selection: TextSelection.collapsed(offset: converted.length),
        );
      }
    }

    // বানান চেক
    if (_spellEnabled) _spellChecker.onTextChanged(_controller.text);
  }

  /// ক্লিকে সাজেশন popup দেখাও
  void _onTapTextField(TapDownDetails details) {
    if (!_spellEnabled || _spellChecker.errors.isEmpty) {
      setState(() => _activeError = null);
      return;
    }
    final pos = _controller.selection.baseOffset;
    if (pos < 0) return;
    final err = _spellChecker.errorAtPosition(pos);
    if (err != null && err.suggestions.isNotEmpty) {
      setState(() {
        _activeError = err;
        _popupOffset = details.localPosition;
      });
    } else {
      setState(() => _activeError = null);
    }
  }

  void _applySuggestion(String word) {
    if (_activeError == null) return;
    final text = _controller.text;
    final newText = text.substring(0, _activeError!.start) +
        word +
        text.substring(_activeError!.end);
    _controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(
          offset: _activeError!.start + word.length),
    );
    setState(() => _activeError = null);
    if (_spellEnabled) _spellChecker.onTextChanged(newText);
  }

  Future<void> _copyAll() async {
    await Clipboard.setData(ClipboardData(text: _controller.text));
    setState(() => _showCopied = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _showCopied = false);
    });
  }

  void _clearAll() {
    _controller.clear();
    setState(() {
      _activeError = null;
      _spellChecker.errors.clear();
    });
  }

  Widget _modePill(InputService input, InputMode m, String label, Color color) {
    final selected = input.mode == m;
    return GestureDetector(
      onTap: () => input.setMode(m),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.22) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? color : Colors.grey.withOpacity(0.4),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? color : Colors.grey,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final input = context.watch<InputService>();

    const textStyle = TextStyle(fontSize: 18, height: 1.6);

    return GestureDetector(
      onTap: () => setState(() => _activeError = null),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── টুলবার ──────────────────────────────────────────
            Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _modePill(input, InputMode.unicode, '🔵 ইউনিকোড', Colors.blue),
                _modePill(input, InputMode.avro, '🟢 অভ্রো', const Color(0xFF006A4E)),
                _modePill(input, InputMode.bijoy, '🔴 বিজয়', Colors.red),

                // বাংলা নম্বর টগল
                GestureDetector(
                  onTap: () => setState(() => _banglaNumbers = !_banglaNumbers),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: _banglaNumbers ? Colors.orange.withOpacity(0.2) : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _banglaNumbers ? Colors.orange : Colors.grey.withOpacity(0.4),
                      ),
                    ),
                    child: Text(
                      _banglaNumbers ? '১২৩' : '123',
                      style: TextStyle(
                        color: _banglaNumbers ? Colors.orange : Colors.grey,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),

                // বানান চেক টগল
                GestureDetector(
                  onTap: () => setState(() {
                    _spellEnabled = !_spellEnabled;
                    if (!_spellEnabled) {
                      _spellChecker.errors.clear();
                      _activeError = null;
                    }
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: _spellEnabled ? Colors.red.withOpacity(0.15) : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _spellEnabled ? Colors.red : Colors.grey.withOpacity(0.4),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.spellcheck, size: 14,
                          color: _spellEnabled ? Colors.red : Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          _spellEnabled ? 'বানান চেক' : 'বানান বন্ধ',
                          style: TextStyle(
                            fontSize: 12,
                            color: _spellEnabled ? Colors.red : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // মোড হিন্ট
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Text(
                    input.modeHint,
                    style: TextStyle(
                        color: colors.onSurface.withOpacity(0.5), fontSize: 11),
                  ),
                  if (_spellEnabled && _spellChecker.isChecking) ...[
                    const SizedBox(width: 8),
                    const SizedBox(
                      width: 10, height: 10,
                      child: CircularProgressIndicator(strokeWidth: 1.5),
                    ),
                  ],
                  if (_spellEnabled && _spellChecker.errors.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Text(
                      '${_spellChecker.errors.length}টি সম্ভাব্য ভুল — ক্লিক করুন',
                      style: const TextStyle(color: Colors.red, fontSize: 11),
                    ),
                  ],
                ],
              ),
            ),

            // ── টেক্সট এরিয়া + আন্ডারলাইন + সাজেশন popup ──────
            Expanded(
              child: Stack(
                children: [
                  // আন্ডারলাইন painter
                  if (_spellEnabled)
                    Positioned.fill(
                      child: CustomPaint(
                        painter: SpellUnderlinePainter(
                          controller: _controller,
                          errors: _spellChecker.errors,
                          textStyle: textStyle,
                        ),
                      ),
                    ),

                  // টেক্সট ফিল্ড
                  Container(
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colors.outline.withOpacity(0.3)),
                    ),
                    child: GestureDetector(
                      onTapDown: _onTapTextField,
                      child: TextField(
                        controller: _controller,
                        focusNode: _focusNode,
                        maxLines: null,
                        expands: true,
                        onChanged: _onTextChanged,
                        style: textStyle,
                        decoration: InputDecoration(
                          hintText: input.mode == InputMode.bijoy
                              ? 'বিজয় লেআউটে টাইপ করুন...'
                              : input.mode == InputMode.avro
                                  ? 'উদাহরণ: amar sonar bangla → আমার সোনার বাংলা'
                                  : 'এখানে লিখুন...',
                          contentPadding: const EdgeInsets.all(16),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),

                  // সাজেশন popup
                  if (_activeError != null && _activeError!.suggestions.isNotEmpty)
                    Positioned(
                      left: _popupOffset.dx.clamp(0, 300),
                      top: _popupOffset.dy + 20,
                      child: Material(
                        elevation: 8,
                        borderRadius: BorderRadius.circular(10),
                        color: colors.surfaceContainerHigh,
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(bottom: 6, left: 4),
                                child: Text('সঠিক বানান:',
                                    style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey,
                                        fontWeight: FontWeight.bold)),
                              ),
                              ..._activeError!.suggestions.map((s) =>
                                InkWell(
                                  onTap: () => _applySuggestion(s),
                                  borderRadius: BorderRadius.circular(6),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                    child: Text(s,
                                        style: const TextStyle(fontSize: 16)),
                                  ),
                                ),
                              ),
                              const Divider(height: 8),
                              InkWell(
                                onTap: () => setState(() => _activeError = null),
                                borderRadius: BorderRadius.circular(6),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  child: const Text('বন্ধ করুন',
                                      style: TextStyle(
                                          fontSize: 12, color: Colors.grey)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ).animate().fadeIn(duration: 150.ms).scale(begin: const Offset(0.95, 0.95)),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // ── নিচের তথ্যবার ──────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: input.mode == InputMode.avro
                        ? const Color(0xFF006A4E).withOpacity(0.15)
                        : input.mode == InputMode.bijoy
                            ? Colors.red.withOpacity(0.15)
                            : Colors.blue.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    input.modeLabel,
                    style: TextStyle(
                      fontSize: 11,
                      color: input.mode == InputMode.avro
                          ? const Color(0xFF006A4E)
                          : input.mode == InputMode.bijoy
                              ? Colors.red
                              : Colors.blue,
                    ),
                  ),
                ),
                Row(
                  children: [
                    Text(
                      '${_controller.text.trim().isEmpty ? 0 : _controller.text.trim().split(RegExp(r"\s+")).length} শব্দ  •  ${_controller.text.length} অক্ষর',
                      style: TextStyle(
                          color: colors.onSurface.withOpacity(0.5), fontSize: 12),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: Icon(_showCopied ? Icons.check : Icons.copy, size: 18),
                      tooltip: 'কপি করুন',
                      color: _showCopied ? Colors.green : null,
                      onPressed: _copyAll,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    ),
                    IconButton(
                      icon: const Icon(Icons.clear_all, size: 18),
                      tooltip: 'মুছুন',
                      onPressed: _clearAll,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
