import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../services/api_service.dart';
import '../widgets/status_bar.dart';
import 'typing_screen.dart';
import 'voice_screen.dart';
import 'ocr_screen.dart';
import 'ansi_converter_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkStatus());
  }

  Future<void> _checkStatus() async {
    if (!mounted) return;
    await context.read<ApiService>().checkStatus();
    if (mounted) Future.delayed(const Duration(seconds: 10), _checkStatus);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        backgroundColor: colors.surfaceContainerHighest,
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF006A4E),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text('বাং',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 10),
            const Text('বাংলা কিবোর্ড',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: const [StatusBar()],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF006A4E),
          tabs: const [
            Tab(icon: Icon(Icons.keyboard, size: 18), text: 'টাইপিং'),
            Tab(icon: Icon(Icons.mic, size: 18), text: 'ভয়েস'),
            Tab(icon: Icon(Icons.document_scanner, size: 18), text: 'ফাইল → টেক্সট'),
            Tab(icon: Icon(Icons.transform, size: 18), text: 'ANSI → Unicode'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          TypingScreen(),
          VoiceScreen(),
          OcrScreen(),
          AnsiConverterScreen(),
        ],
      ).animate().fadeIn(duration: 300.ms),
    );
  }
}
