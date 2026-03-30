import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/ansi_unicode_service.dart';

class AnsiConverterScreen extends StatefulWidget {
  const AnsiConverterScreen({super.key});

  @override
  State<AnsiConverterScreen> createState() => _AnsiConverterScreenState();
}

class _AnsiConverterScreenState extends State<AnsiConverterScreen> {
  final TextEditingController _inputController = TextEditingController();
  final TextEditingController _outputController = TextEditingController();

  String _selectedFont = 'SutonnyMJ';
  bool _showCopied = false;
  bool _autoDetect = true;

  final List<String> _fonts = [
    'SutonnyMJ',
    'Adorsho Lipi',
    'Boishakhi',
    'Prothom',
    'Bijoy 52',
    'Bijoy Baijra',
  ];

  void _convert() {
    final input = _inputController.text;
    if (input.isEmpty) return;

    String result;
    final isBijoy = _selectedFont.toLowerCase().contains('bijoy');

    if (_autoDetect && !AnsiToUnicodeService.looksLikeAnsi(input)) {
      // ইতিমধ্যে Unicode মনে হচ্ছে
      setState(() {
        _outputController.text = input;
      });
      _showSnack('⚠️ এই টেক্সট ইতিমধ্যে Unicode মনে হচ্ছে');
      return;
    }

    result = AnsiToUnicodeService.autoConvert(input, isBijoy: isBijoy);

    setState(() {
      _outputController.text = result;
    });
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 2)),
    );
  }

  Future<void> _copyOutput() async {
    if (_outputController.text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: _outputController.text));
    setState(() => _showCopied = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _showCopied = false);
    });
  }

  Future<void> _pasteInput() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null) {
      _inputController.text = data!.text!;
      _convert();
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    _outputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── শিরোনাম ও ফন্ট সিলেক্টর ──────────────────────────
          Row(
            children: [
              const Text('ফন্ট:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(width: 10),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _fonts.map((font) {
                      final selected = _selectedFont == font;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(font, style: const TextStyle(fontSize: 12)),
                          selected: selected,
                          selectedColor: const Color(0xFF006A4E).withOpacity(0.3),
                          onSelected: (_) => setState(() => _selectedFont = font),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              // অটো-ডিটেক্ট টগল
              Row(
                children: [
                  const Text('অটো', style: TextStyle(fontSize: 12)),
                  Switch(
                    value: _autoDetect,
                    onChanged: (v) => setState(() => _autoDetect = v),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          // ── দুই কলাম layout ───────────────────────────────────
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // বাম: ANSI input
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'ANSI টেক্সট (পুরনো ফন্ট)',
                              style: TextStyle(fontSize: 12, color: Colors.red),
                            ),
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.paste, size: 16),
                            label: const Text('পেস্ট করুন'),
                            onPressed: _pasteInput,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.red.withOpacity(0.3)),
                          ),
                          child: TextField(
                            controller: _inputController,
                            maxLines: null,
                            expands: true,
                            onChanged: (_) => _convert(),
                            style: const TextStyle(fontSize: 15, height: 1.6),
                            decoration: const InputDecoration(
                              hintText: 'এখানে ANSI টেক্সট পেস্ট করুন...',
                              contentPadding: EdgeInsets.all(12),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // মাঝে: তীর
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF006A4E).withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.arrow_forward,
                            color: Color(0xFF006A4E)),
                      ),
                      const SizedBox(height: 8),
                      const Text('Unicode',
                          style: TextStyle(fontSize: 11, color: Color(0xFF006A4E))),
                    ],
                  ),
                ),

                // ডান: Unicode output
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFF006A4E).withOpacity(0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'ইউনিকোড বাংলা',
                              style: TextStyle(fontSize: 12, color: Color(0xFF006A4E)),
                            ),
                          ),
                          TextButton.icon(
                            icon: Icon(_showCopied ? Icons.check : Icons.copy, size: 16),
                            label: Text(_showCopied ? 'কপি হয়েছে!' : 'কপি করুন'),
                            style: TextButton.styleFrom(
                              foregroundColor: _showCopied ? Colors.green : null,
                            ),
                            onPressed: _copyOutput,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: const Color(0xFF006A4E).withOpacity(0.3)),
                          ),
                          child: TextField(
                            controller: _outputController,
                            maxLines: null,
                            expands: true,
                            readOnly: true,
                            style: const TextStyle(fontSize: 15, height: 1.6),
                            decoration: const InputDecoration(
                              hintText: 'ইউনিকোড টেক্সট এখানে দেখাবে...',
                              contentPadding: EdgeInsets.all(12),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // ── তথ্য ──────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              '💡 পুরনো Word ফাইল বা ওয়েবসাইট থেকে বাংলা টেক্সট কপি করে এখানে পেস্ট করুন। '
              'SutonnyMJ, Adorsho Lipi, Bijoy ইত্যাদি ANSI ফন্টের টেক্সট ইউনিকোডে রূপান্তর হবে।',
              style: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms);
  }
}
