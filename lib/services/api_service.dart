import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class ApiService extends ChangeNotifier {
  static const String _baseUrl = 'http://10.27.232.208:8765';

  bool _isOnline = false;
  bool _backendReady = false;
  String _whisperMode = 'base (offline)';

  bool get isOnline => _isOnline;
  bool get backendReady => _backendReady;
  String get whisperMode => _whisperMode;

  // ── Status check ─────────────────────────────────────────────────
  Future<void> checkStatus() async {
    try {
      final res = await http
          .get(Uri.parse('$_baseUrl/status'))
          .timeout(const Duration(seconds: 3));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        _isOnline = data['online'] ?? false;
        _backendReady = data['model_ready'] ?? false;
        _whisperMode = data['whisper_mode'] ?? 'unknown';
        notifyListeners();
      }
    } catch (_) {
      _backendReady = false;
      notifyListeners();
    }
  }

  // ── Voice to Text ─────────────────────────────────────────────────
  Future<String> voiceToText(String audioPath) async {
    final file = File(audioPath);
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$_baseUrl/voice-to-text'),
    );
    request.files.add(await http.MultipartFile.fromPath(
      'audio',
      audioPath,
      contentType: MediaType('audio', 'wav'),
    ));

    final streamed = await request.send();
    final res = await http.Response.fromStream(streamed);

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return data['text'] ?? '';
    }
    throw Exception('Voice to text failed: ${res.statusCode}');
  }

  // ── Spell Suggestions ─────────────────────────────────────────────
  Future<Map<String, dynamic>> spellSuggest(String word) async {
    final res = await http.post(
      Uri.parse('$_baseUrl/spell-suggest'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'word': word, 'limit': 5}),
    );
    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    }
    return {'suggestions': [], 'correct': true};
  }

  // ── Image to Text ─────────────────────────────────────────────────
  Future<String> imageToText(String imagePath) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$_baseUrl/image-to-text'),
    );
    request.files.add(await http.MultipartFile.fromPath('image', imagePath));

    final streamed = await request.send();
    final res = await http.Response.fromStream(streamed);

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return data['text'] ?? '';
    }
    throw Exception('Image to text failed');
  }

  // ── PDF to Text ───────────────────────────────────────────────────
  Future<String> pdfToText(String pdfPath) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$_baseUrl/pdf-to-text'),
    );
    request.files.add(await http.MultipartFile.fromPath('file', pdfPath));

    final streamed = await request.send();
    final res = await http.Response.fromStream(streamed);

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return data['text'] ?? '';
    }
    throw Exception('PDF to text failed');
  }

  // ── Word to Text ──────────────────────────────────────────────────
  Future<String> wordToText(String docPath) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$_baseUrl/word-to-text'),
    );
    request.files.add(await http.MultipartFile.fromPath('file', docPath));

    final streamed = await request.send();
    final res = await http.Response.fromStream(streamed);

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return data['text'] ?? '';
    }
    throw Exception('Word to text failed');
  }
}
