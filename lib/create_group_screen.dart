import 'package:flutter/material.dart'; // تصحيح حرف i
import 'package:connect/models.dart';
import 'package:connect/services.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final DatabaseService _db = DatabaseService();
  final AuthService _auth = AuthService();

  final TextEditingController _nameController = TextEditingController();
  final Set<String> _selectedUsers = {};

  bool _loading = false;

  Future<void> _createGroup() async {
    final name = _nameController.text.trim();

    // التحقق من المدخلات
    if (name.isEmpty) {
      _show("اكتب اسم المجموعة");
      return;
    }

    if (_selectedUsers.isEmpty) {
      _show("اختر أعضاء المجموعة");
      return;
    }

    setState(() => _loading = true);

    try {
      final currentUserId = _auth.currentUser!.uid;

      // إضافة صاحب المجموعة للأعضاء المختارين
      final members = <String>{..._selectedUsers, currentUserId}.toList();

      // إنشاء المجموعة والحصول على المعرف (ID) الخاص بها
      final String? groupId = await _db.createGroupChat(
        groupName: name,
        members: members,
      );

      if (!mounted) return;

      // العودة للشاشة السابقة وتمرير المعرف (اختياري لاستخدامه في فتح المحادثة فوراً)
      Navigator.pop(context, groupId);
    } catch (e) {
      _show("فشل إنشاء المجموعة: $e");
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  // دالة مساعدة لإظهار الرسائل
  void _show(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = _auth.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(title: const Text("إنشاء مجموعة")),
      body: Column(
        children: [
          // حقل إدخال اسم المجموعة
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: "اسم المجموعة",
                hintText: "مثلاً: مجموعة العمل",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.group),
              ),
            ),
          ),

          const Divider(height: 1),

          // نص توضيحي
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text(
              "اختر الأعضاء",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),

          // قائمة المستخدمين
          Expanded(
            child: StreamBuilder<List<UserModel>>(
              stream: _db.getUsers(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return const Center(
                    child: Text("حدث خطأ في تحميل المستخدمين"),
                  );
                }

                // استبعاد المستخدم الحالي من القائمة لكي لا يختار نفسه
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
                    final isSelected = _selectedUsers.contains(user.uid);

                    return CheckboxListTile(
                      value: isSelected,
                      onChanged: (val) {
                        setState(() {
                          if (val == true) {
                            _selectedUsers.add(user.uid);
                          } else {
                            _selectedUsers.remove(user.uid);
                          }
                        });
                      },
                      title: Text(user.name),
                      secondary: CircleAvatar(
                        child: Text(user.name[0].toUpperCase()),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // زر إنشاء المجموعة
          Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _loading ? null : _createGroup,
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "إنشاء المجموعة",
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
