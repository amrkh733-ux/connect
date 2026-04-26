import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connect/models.dart';

/// ================= AUTH SERVICE =================
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseService _dbService = DatabaseService();

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // تسجيل الدخول المجهول (مع حفظ بيانات المستخدم في Firestore)
  Future<UserCredential?> signInAnonymously(String name) async {
    try {
      UserCredential result = await _auth.signInAnonymously();
      User? user = result.user;

      if (user != null) {
        // إنشاء مودل للمستخدم الجديد وحفظه
        UserModel newUser = UserModel(
          uid: user.uid,
          name: name,
          email: "",
          isOnline: true,
          lastSeen: DateTime.now(),
          profilePic: '',
        );
        await _dbService.saveUser(newUser);
      }
      return result;
    } catch (e) {
      debugPrint("Auth error: $e");
      return null;
    }
  }

  Future<void> signOut() async {
    try {
      if (currentUser != null) {
        // تحديث الحالة إلى غير متصل قبل الخروج
        await _dbService.updateOnlineStatus(currentUser!.uid, false);
      }
      await _auth.signOut();
    } catch (e) {
      debugPrint("Sign out error: $e");
    }
  }
}

/// ================= DATABASE SERVICE =================
class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ================= USERS =================
  Future<void> saveUser(UserModel user) async {
    await _db
        .collection('users')
        .doc(user.uid)
        .set(user.toMap(), SetOptions(merge: true));
  }

  Future<void> updateOnlineStatus(String uid, bool isOnline) async {
    try {
      await _db.collection('users').doc(uid).update({
        'isOnline': isOnline,
        'lastSeen': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint("Online status error: $e");
    }
  }

  Stream<List<UserModel>> getUsers() {
    return _db.collection('users').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return UserModel.fromMap(data);
      }).toList();
    });
  }

  // ================= CHAT (1-1) =================
  String getChatRoomId(String a, String b) {
    final ids = [a, b];
    ids.sort();
    return ids.join("_");
  }

  Future<void> sendMessage(MessageModel message) async {
    final chatRoomId = getChatRoomId(message.senderId, message.receiverId);

    final messageRef = _db
        .collection('chats')
        .doc(chatRoomId)
        .collection('messages')
        .doc();

    final msgData = message.toMap();
    msgData['messageId'] = messageRef.id;
    msgData['timeSent'] = FieldValue.serverTimestamp();

    await _db.collection('chats').doc(chatRoomId).set({
      'participants': [message.senderId, message.receiverId],
      'lastMessage': message.text,
      'lastTime': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await messageRef.set(msgData);
  }

  Stream<List<MessageModel>> getMessages(String currentId, String otherId) {
    final chatRoomId = getChatRoomId(currentId, otherId);

    return _db
        .collection('chats')
        .doc(chatRoomId)
        .collection('messages')
        .orderBy('timeSent', descending: false)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return MessageModel.fromMap(data);
          }).toList();
        });
  }

  // ================= GROUPS =================

  Future<String> createGroupChat({
    required String groupName,
    required List<String> members,
  }) async {
    final docRef = _db.collection('groups').doc();

    await docRef.set({
      'id': docRef.id,
      'name': groupName,
      'members': members,
      'createdAt': FieldValue.serverTimestamp(),
      'lastMessage': 'تم إنشاء المجموعة',
      'lastTime': FieldValue.serverTimestamp(),
    });

    return docRef.id;
  }

  Stream<List<GroupModel>> getGroups() {
    return _db.collection('groups').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return GroupModel.fromMap(doc.id, data);
      }).toList();
    });
  }

  Future<void> sendGroupMessage(String groupId, MessageModel message) async {
    final messageRef = _db
        .collection('groups')
        .doc(groupId)
        .collection('messages')
        .doc();

    final msgData = message.toMap();
    msgData['messageId'] = messageRef.id;
    msgData['timeSent'] = FieldValue.serverTimestamp();

    await _db.collection('groups').doc(groupId).update({
      'lastMessage': message.text,
      'lastTime': FieldValue.serverTimestamp(),
    });

    await messageRef.set(msgData);
  }

  Stream<List<MessageModel>> getGroupMessages(String groupId) {
    return _db
        .collection('groups')
        .doc(groupId)
        .collection('messages')
        .orderBy('timeSent', descending: false)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return MessageModel.fromMap(data);
          }).toList();
        });
  }

  // 👇 الكود المطلوب: دالة حذف جميع المستخدمين مؤقتاً
  Future<void> deleteAllUsersDirectly() async {
    try {
      final usersSnapshot = await _db.collection('users').get();
      WriteBatch batch = _db.batch();

      for (var doc in usersSnapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
      debugPrint("✅ تم حذف جميع مستندات المستخدمين بنجاح");
    } catch (e) {
      debugPrint("❌ فشل الحذف الشامل: $e");
    }
  }
}
