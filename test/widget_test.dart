import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import '../lib/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const connect()); // تأكد أن الحرف c صغير كما كتبته أنت
}

class connect extends StatelessWidget {
  const connect({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Connect',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF075E54)),
        useMaterial3: true,
      ),
      home: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF075E54),
          title: const Text('Connect', style: TextStyle(color: Colors.white)),
        ),
        body: const Center(child: Text('مرحباً بك في تطبيق تواصل!')),
      ),
    );
  }
}
