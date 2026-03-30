import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../services/api_service.dart';

class VoiceScreen extends StatefulWidget {
  const VoiceScreen({super.key});

  @override
  State<VoiceScreen> createState() => _VoiceScreenState();
}

class _VoiceScreenState extends State<VoiceScreen> {
  bool _isRecording = false;
  bool _isProcessing = false;
  String _resultText = '';
  String _errorText = '';
  Timer? _timer;
  int _seconds = 0;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _toggleRecording() async {
    if (_isRecording) {
      await _stopRecording();
    } else {
      await _startRecording();
    }
  }

  Future<void> _startRecording() async {
    setState(() {
      _isRecording = true;
      _seconds = 0;
      _errorText = '';
      _resultText = '';
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _seconds++);
    });
  }

  Future<void> _stopRecording() async {
    _timer?.cancel();

    setState(() {
      _isRecording = false;
      _isProcessing = true;
    });

    await Future.delayed(const Duration(seconds: 2));

    try {
      // Temporary demo result
      setState(() {
        _resultText = 'এটি একটি ডেমো ভয়েস টেক্সট ফলাফল';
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
    final api = context.watch<ApiService>();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: api.isOnline
                  ? Colors.green.withOpacity(0.2)
                  : Colors.orange.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: api.isOnline ? Colors.green : Colors.orange,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  api.isOnline ? Icons.cloud : Icons.storage,
                  size: 16,
                  color: api.isOnline ? Colors.green : Colors.orange,
                ),
                const SizedBox(width: 8),
                Text(
                  api.isOnline
                      ? 'অনলাইন মোড'
                      : 'অফলাইন মোড',
                  style: TextStyle(
                    color: api.isOnline
                        ? Colors.green
                        : Colors.orange,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 48),

          GestureDetector(
            onTap: _isProcessing ? null : _toggleRecording,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _isRecording
                    ? Colors.red
                    : colors.primaryContainer,
              ),
              child: _isProcessing
                  ? const Center(
                child: CircularProgressIndicator(),
              )
                  : Icon(
                _isRecording
                    ? Icons.stop
                    : Icons.mic,
                size: 48,
                color: _isRecording
                    ? Colors.white
                    : colors.primary,
              ),
            )
                .animate(target: _isRecording ? 1 : 0)
                .scaleXY(end: 1.08, duration: 600.ms)
                .then()
                .scaleXY(end: 1.0, duration: 600.ms),
          ),

          const SizedBox(height: 24),

          Text(
            _isRecording
                ? '${_seconds ~/ 60}:${(_seconds % 60).toString().padLeft(2, '0')} — রেকর্ড হচ্ছে...'
                : _isProcessing
                ? 'প্রসেস হচ্ছে...'
                : 'মাইক্রোফোন বোতাম চাপুন',
            style: TextStyle(
              fontSize: 16,
              color: _isRecording
                  ? Colors.red
                  : colors.onSurface.withOpacity(0.7),
            ),
          ),

          const SizedBox(height: 32),

          if (_resultText.isNotEmpty)
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SelectableText(
                  _resultText,
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ),

          if (_errorText.isNotEmpty)
            Text(
              _errorText,
              style: const TextStyle(color: Colors.red),
            ),
        ],
      ),
    );
  }
}