import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'services/api_service.dart';
import 'services/avro_service.dart';
import 'services/input_service.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ApiService()),
        ChangeNotifierProvider(create: (_) => AvroService()),
        ChangeNotifierProvider(create: (_) => InputService()),
      ],
      child: const BanglaKeyboardApp(),
    ),
  );
}

class BanglaKeyboardApp extends StatelessWidget {
  const BanglaKeyboardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'বাংলা কিবোর্ড',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF006A4E), // Bangladesh green
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'SolaimanLipi',
      ),
      home: const HomeScreen(),
    );
  }
}
