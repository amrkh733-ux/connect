import 'package:flutter/material.dart'; // تصحيح حرف i
import 'package:connect/app_theme.dart';
import 'package:connect/models.dart';
import 'package:connect/services.dart';
import 'package:connect/chat_room.dart';
import 'package:connect/create_group_screen.dart'; // تأكد من صحة المسار

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen>
    with SingleTickerProviderStateMixin {
  final DatabaseService _databaseService = DatabaseService();
  final AuthService _authService = AuthService();

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;

    // إذا لم يكن هناك مستخدم، نمنع الوصول للشاشة
    if (user == null) {
      return const Scaffold(body: Center(child: Text("يجب تسجيل الدخول")));
    }

    final currentUserId = user.uid;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("تواصل"),
        elevation: 0.5,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primaryColor,
          labelColor: AppTheme.primaryColor, // لون النص المختار
          unselectedLabelColor: Colors.grey, // لون النص غير المختار
          tabs: const [
            Tab(text: "المستخدمين"),
            Tab(text: "المجموعات"),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.group_add),
            tooltip: "إنشاء مجموعة",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CreateGroupScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "تسجيل الخروج",
            onPressed: () async {
              await _authService.signOut();
              // يفضل العودة لصفحة التسجيل هنا إذا لم يكن هناك مستمع لتغيير الحالة
            },
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // ================= شاشة المستخدمين =================
          StreamBuilder<List<UserModel>>(
            stream: _databaseService.getUsers(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return const Center(child: Text("حدث خطأ ما"));
              }

              final users = snapshot.data!
                  .where((u) => u.uid != currentUserId)
                  .toList();

              if (users.isEmpty) {
                return const Center(child: Text("لا يوجد مستخدمين متاحين"));
              }

              return ListView.builder(
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final user = users[index];

                  return ListTile(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatRoomScreen(
                            userName: user.name,
                            targetUserId: user.uid,
                            isGroup: false, // تحديد أنها دردشة خاصة
                          ),
                        ),
                      );
                    },
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                      child: Text(
                        user.name.isNotEmpty ? user.name[0].toUpperCase() : "?",
                        style: TextStyle(color: AppTheme.primaryColor),
                      ),
                    ),
                    title: Text(user.name),
                    subtitle: Text(
                      user.isOnline ? "متصل الآن" : "غير متصل",
                      style: TextStyle(
                        color: user.isOnline ? Colors.green : Colors.grey,
                      ),
                    ),
                  );
                },
              );
            },
          ),

          // ================= شاشة المجموعات =================
          StreamBuilder<List<GroupModel>>(
            stream: _databaseService.getGroups(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return const Center(child: Text("حدث خطأ أثناء جلب المجموعات"));
              }

              // عرض المجموعات التي يكون المستخدم عضواً فيها فقط
              final groups = snapshot.data!
                  .where((g) => g.members.contains(currentUserId))
                  .toList();

              if (groups.isEmpty) {
                return const Center(child: Text("لم تنضم لأي مجموعة بعد"));
              }

              return ListView.builder(
                itemCount: groups.length,
                itemBuilder: (context, index) {
                  final group = groups[index];

                  return ListTile(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatRoomScreen(
                            userName: group.name,
                            targetUserId: group.id,
                            isGroup: true,
                          ),
                        ),
                      );
                    },
                    leading: CircleAvatar(
                      backgroundColor: Colors.grey[200],
                      child: const Icon(Icons.group, color: Colors.blueGrey),
                    ),
                    title: Text(group.name),
                    subtitle: Text("${group.members.length} أعضاء"),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
