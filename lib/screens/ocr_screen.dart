import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../services/api_service.dart';

class OcrScreen extends StatefulWidget {
  const OcrScreen({super.key});

  @override
  State<OcrScreen> createState() => _OcrScreenState();
}

class _OcrScreenState extends State<OcrScreen> {
  bool _isProcessing = false;
  String _resultText = '';
  String _errorText = '';
  String _fileName = '';

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'bmp', 'pdf', 'docx', 'doc'],
    );

    if (result == null || result.files.isEmpty) return;

    final file = result.files.first;
    final path = file.path;
    if (path == null) return;

    setState(() {
      _isProcessing = true;
      _errorText = '';
      _resultText = '';
      _fileName = file.name;
    });

    try {
      final api = context.read<ApiService>();
      String text;
      final ext = file.extension?.toLowerCase() ?? '';

      if (['jpg', 'jpeg', 'png', 'bmp'].contains(ext)) {
        text = await api.imageToText(path);
      } else if (ext == 'pdf') {
        text = await api.pdfToText(path);
      } else if (['docx', 'doc'].contains(ext)) {
        text = await api.wordToText(path);
      } else {
        throw Exception('অসমর্থিত ফাইল ধরন');
      }

      setState(() {
        _resultText = text;
        _isProcessing = false;
      });
    } catch (e) {
      setState(() {
        _isProcessing = false;
        _errorText = 'ত্রুটি: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Supported formats
          Wrap(
            spacing: 8,
            children: ['📷 JPG/PNG', '📄 PDF', '📝 DOCX']
                .map((f) => Chip(label: Text(f)))
                .toList(),
          ),

          const SizedBox(height: 24),

          // Drop zone / pick button
          GestureDetector(
            onTap: _isProcessing ? null : _pickFile,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: double.infinity,
              height: 140,
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: colors.primary.withOpacity(0.5),
                  width: 2,
                  style: BorderStyle.solid,
                ),
              ),
              child: _isProcessing
                  ? const Center(child: CircularProgressIndicator())
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.upload_file, size: 48, color: colors.primary),
                        const SizedBox(height: 8),
                        Text(
                          'ফাইল বেছে নিন',
                          style: TextStyle(color: colors.primary, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Image, PDF অথবা Word ফাইল',
                          style: TextStyle(color: colors.onSurface.withOpacity(0.5), fontSize: 12),
                        ),
                      ],
                    ),
            ),
          ),

          if (_fileName.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.insert_drive_file, size: 16),
                const SizedBox(width: 6),
                Text(_fileName, style: const TextStyle(fontSize: 13)),
              ],
            ),
          ],

          const SizedBox(height: 16),

          // Result area
          if (_resultText.isNotEmpty)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('টেক্সট:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Row(
                        children: [
                          TextButton.icon(
                            icon: const Icon(Icons.copy, size: 16),
                            label: const Text('কপি করুন'),
                            onPressed: () => Clipboard.setData(ClipboardData(text: _resultText)),
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.clear, size: 16),
                            label: const Text('মুছুন'),
                            onPressed: () => setState(() => _resultText = ''),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: colors.outline.withOpacity(0.3)),
                      ),
                      child: SingleChildScrollView(
                        child: SelectableText(
                          _resultText,
                          style: const TextStyle(fontSize: 16, height: 1.7),
                        ),
                      ),
                    ),
                  ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
                ],
              ),
            ),

          if (_errorText.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.errorContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(_errorText, style: TextStyle(color: colors.onErrorContainer)),
            ),
        ],
      ),
    );
  }
}
