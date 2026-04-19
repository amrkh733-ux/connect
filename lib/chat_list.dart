import 'package:flutter/material.dart';
import 'package:connect/app_theme.dart'; // تأكد من صحة المسارات لديك
import 'package:connect/models.dart';
import 'package:connect/services.dart';
import 'package:connect/chat_room.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final DatabaseService _databaseService = DatabaseService();
  final AuthService _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    final String currentUserId = _authService.currentUser?.uid ?? "";

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("تواصل"),
        elevation: 0.5,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: "تسجيل الخروج",
            onPressed: () async {
              await _authService.signOut();
            },
          ),
        ],
      ),
      // استخدمنا LayoutBuilder لتجنب مشاكل القياسات في الشاشات المختلفة
      body: SafeArea(
        child: StreamBuilder<List<UserModel>>(
          stream: _databaseService.getUsers(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return const Center(child: Text("حدث خطأ في جلب البيانات"));
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.person_off_outlined,
                      size: 64,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 10),
                    Text("لا يوجد مستخدمين متاحين حالياً"),
                  ],
                ),
              );
            }

            final users = snapshot.data!
                .where((user) => user.uid != currentUserId)
                .toList();

            return ListView.separated(
              // shrinkWrap تساعد في حل بعض مشاكل الـ Overflow في الـ Web
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: users.length,
              separatorBuilder: (context, index) => const Divider(
                height: 1,
                indent: 85,
                color: Color(0xFFF1F1F1),
              ),
              itemBuilder: (context, index) {
                final user = users[index];

                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical:
                        2, // قللنا الـ vertical padding قليلاً لحل مشكلة الـ 1 بكسل
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChatRoomScreen(
                          userName: user.name,
                          targetUserId: user.uid, // تأكد من تمرير المعرف أيضاً
                        ),
                      ),
                    );
                  },
                  leading: Stack(
                    children: [
                      CircleAvatar(
                        radius:
                            28, // صغرنا القطر قليلاً من 30 إلى 28 لضمان المساحة
                        backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                        child: Text(
                          user.name.isNotEmpty
                              ? user.name[0].toUpperCase()
                              : "?",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ),
                      if (user.isOnline)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: AppTheme.accentColor,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                          ),
                        ),
                    ],
                  ),
                  title: Text(
                    user.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Text(
                    user.isOnline ? "متصل الآن" : "آخر ظهور قريب",
                    style: TextStyle(
                      color: user.isOnline ? AppTheme.accentColor : Colors.grey,
                      fontSize: 13,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: Colors.grey,
                  ),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.message_rounded),
      ),
    );
  }
}
