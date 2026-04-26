import 'package:cloud_firestore/cloud_firestore.dart';

/// ================= USER MODEL =================
class UserModel {
  final String uid;
  final String name;
  final String email;
  final String profilePic;
  final bool isOnline;
  final DateTime? lastSeen;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.profilePic,
    required this.isOnline,
    this.lastSeen,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? 'مستخدم جديد',
      email: map['email'] ?? '',
      profilePic: map['profilePic'] ?? '',
      isOnline: map['isOnline'] ?? false,
      lastSeen: map['lastSeen'] != null
          ? (map['lastSeen'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'profilePic': profilePic,
      'isOnline': isOnline,
      'lastSeen': FieldValue.serverTimestamp(),
    };
  }
}

/// ================= MESSAGE MODEL =================
class MessageModel {
  final String senderId;
  final String?
  senderName; // 🔥 هذا الحقل هو الذي سيحل مشكلة "الاسم فوق الرسالة"
  final String receiverId;
  final String text;
  final String messageId;
  final DateTime timeSent;
  final bool isSeen;

  MessageModel({
    required this.senderId,
    this.senderName, // أضفناه هنا ليظهر في المجموعات
    required this.receiverId,
    required this.text,
    required this.messageId,
    required this.timeSent,
    required this.isSeen,
  });

  factory MessageModel.fromMap(Map<String, dynamic> map) {
    return MessageModel(
      senderId: map['senderId'] ?? '',
      senderName: map['senderName'], // جلب الاسم من Firestore
      receiverId: map['receiverId'] ?? '',
      text: map['text'] ?? '',
      messageId: map['messageId'] ?? '',
      timeSent: map['timeSent'] != null
          ? (map['timeSent'] as Timestamp).toDate()
          : DateTime.now(),
      isSeen: map['isSeen'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'senderName': senderName, // حفظ الاسم في Firestore عند الإرسال
      'receiverId': receiverId,
      'text': text,
      'messageId': messageId,
      'timeSent': FieldValue.serverTimestamp(),
      'isSeen': isSeen,
    };
  }
}

/// ================= GROUP MODEL =================
class GroupModel {
  final String id;
  final String name;
  final List<String> members;
  final String lastMessage;
  final DateTime? lastTime;

  GroupModel({
    required this.id,
    required this.name,
    required this.members,
    required this.lastMessage,
    this.lastTime,
  });

  factory GroupModel.fromMap(String id, Map<String, dynamic> map) {
    return GroupModel(
      id: id,
      name: map['name'] ?? '',
      members: List<String>.from(map['members'] ?? []),
      lastMessage: map['lastMessage'] ?? '',
      lastTime: map['lastTime'] != null
          ? (map['lastTime'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'members': members,
      'lastMessage': lastMessage,
      'lastTime': FieldValue.serverTimestamp(),
    };
  }
}
