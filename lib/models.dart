import 'package:cloud_firestore/cloud_firestore.dart';

// 1. نموذج المستخدم (User Model)
class UserModel {
  final String uid;
  final String name;
  final String email;
  final String profilePic;
  final bool isOnline;
  final DateTime lastSeen;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.profilePic,
    required this.isOnline,
    required this.lastSeen,
  });

  // تحويل البيانات من Firestore إلى Object مع حماية من الـ null
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? 'مستخدم جديد',
      email: map['email'] ?? '',
      profilePic: map['profilePic'] ?? '',
      isOnline: map['isOnline'] ?? false,
      // معالجة التوقيت: إذا كان null نستخدم الوقت الحالي
      lastSeen: map['lastSeen'] != null
          ? (map['lastSeen'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'profilePic': profilePic,
      'isOnline': isOnline,
      'lastSeen': lastSeen, // سيتم استبداله بـ ServerTimestamp في الـ Service
    };
  }
}

// 2. نموذج الرسالة (Message Model)
class MessageModel {
  final String senderId;
  final String receiverId;
  final String text;
  final DateTime timeSent;
  final String messageId;
  final bool isSeen;

  MessageModel({
    required this.senderId,
    required this.receiverId,
    required this.text,
    required this.timeSent,
    required this.messageId,
    required this.isSeen,
  });

  factory MessageModel.fromMap(Map<String, dynamic> map) {
    return MessageModel(
      senderId: map['senderId'] ?? '',
      receiverId: map['receiverId'] ?? '',
      text: map['text'] ?? '',
      // حماية مهمة جداً: عند استخدام ServerTimestamp، القيمة تكون null في أول أجزاء من الثانية
      timeSent: map['timeSent'] != null
          ? (map['timeSent'] as Timestamp).toDate()
          : DateTime.now(),
      messageId: map['messageId'] ?? '',
      isSeen: map['isSeen'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'receiverId': receiverId,
      'text': text,
      'timeSent': timeSent, // سيتم استبداله بـ ServerTimestamp في الـ Service
      'messageId': messageId,
      'isSeen': isSeen,
    };
  }
}

// 3. نموذج ملخص المحادثة (للصفحة الرئيسية)
class ChatSummaryModel {
  final String contactName;
  final String contactId;
  final String lastMessage;
  final DateTime lastTime;
  final String profilePic;

  ChatSummaryModel({
    required this.contactName,
    required this.contactId,
    required this.lastMessage,
    required this.lastTime,
    required this.profilePic,
  });

  factory ChatSummaryModel.fromMap(Map<String, dynamic> map) {
    return ChatSummaryModel(
      contactName: map['contactName'] ?? '',
      contactId: map['contactId'] ?? '',
      lastMessage: map['lastMessage'] ?? '',
      lastTime: map['lastTime'] != null
          ? (map['lastTime'] as Timestamp).toDate()
          : DateTime.now(),
      profilePic: map['profilePic'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'contactName': contactName,
      'contactId': contactId,
      'lastMessage': lastMessage,
      'lastTime': lastTime,
      'profilePic': profilePic,
    };
  }
}
