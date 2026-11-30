import 'package:flutter/material.dart';

import 'config.dart';
import 'screens/age_gate_screen.dart';
import 'screens/home_screen.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();
  runApp(const RomanticGirlfriendApp());
}

class RomanticGirlfriendApp extends StatelessWidget {
  const RomanticGirlfriendApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE91E63),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFFFF5F8),
      ),
      home: StorageService.ageVerified
          ? const HomeScreen()
          : const AgeGateScreen(),
    );
  }
}
