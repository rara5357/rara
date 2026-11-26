import 'package:flutter/material.dart';
import 'welcome_screen.dart';
import 'notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.initialize();
  runApp(const BSenseApp());
}

class BSenseApp extends StatelessWidget {
  const BSenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    const teal = Color(0xFF239B91);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'B-SENSE',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: teal),
        scaffoldBackgroundColor: const Color(0xFFF5F9F8),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF5F9F8),
          foregroundColor: Color(0xFF183B39),
          elevation: 0,
        ),
      ),
      home: const WelcomeScreen(),
    );
  }
}
