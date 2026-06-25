import 'package:flutter/material.dart';
import 'presentation/auth/auth_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TrepApp());
}

class TrepApp extends StatelessWidget {
  const TrepApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TREP',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const AuthScreen(),
    );
  }
}
