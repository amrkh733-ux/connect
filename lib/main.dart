import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

// استيراد الملفات الخاصة بمشروعك
import 'package:connect/firebase_options.dart';
import 'package:connect/app_theme.dart';
import 'package:connect/chat_list.dart';
import 'package:connect/services.dart';
import 'package:connect/models.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const ConnectApp());
}

class ConnectApp extends StatelessWidget {
  const ConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Connect App',
      theme: AppTheme.lightTheme,
      // نستخدم StreamBuilder لمراقبة هل المستخدم سجل دخوله أم لا
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          // إذا كان مسجل دخول، يذهب للقائمة، وإذا لا، يذهب لشاشة "اكتب اسمك"
          if (snapshot.hasData) {
            return const ChatListScreen();
          }
          return const UserSetupScreen();
        },
      ),
    );
  }
}

// --- شاشة إدخال الاسم (تظهر لأول مرة فقط) ---
class UserSetupScreen extends StatefulWidget {
  const UserSetupScreen({super.key});

  @override
  State<UserSetupScreen> createState() => _UserSetupScreenState();
}

class _UserSetupScreenState extends State<UserSetupScreen> {
  final TextEditingController _nameController = TextEditingController();
  bool _isLoading = false;

  void _startApp() async {
    if (_nameController.text.trim().isEmpty) return;

    setState(() => _isLoading = true);

    try {
      // 1. تسجيل دخول تلقائي (Anonymous) لتبسيط التجربة حالياً
      UserCredential userCredential = await FirebaseAuth.instance
          .signInAnonymously();

      // 2. حفظ بياناتك في Firestore لكي يراك الآخرون
      UserModel newUser = UserModel(
        uid: userCredential.user!.uid,
        name: _nameController.text.trim(),
        email: "",
        profilePic: "",
        isOnline: true,
        lastSeen: DateTime.now(),
      );

      await DatabaseService().saveUser(newUser);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("خطأ: $e")));
    }

    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.chat_bubble_outline,
              size: 80,
              color: AppTheme.primaryColor,
            ),
            const SizedBox(height: 20),
            const Text(
              "مرحباً بك في تواصل",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text("من فضلك أدخل اسمك للبدء"),
            const SizedBox(height: 30),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                hintText: "اسمك الكريم",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                prefixIcon: const Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _startApp,
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("ابدأ الآن"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
