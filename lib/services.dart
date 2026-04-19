import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connect/models.dart';

// --- خدمة المصادقة (Authentication) ---
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseService _dbService = DatabaseService();

  // الحصول على المستخدم الحالي
  User? get currentUser => _auth.currentUser;

  // Stream لمراقبة حالة المستخدم (هل هو مسجل أم لا)
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // 1. تسجيل الدخول المجهول (لسرعة البدء كما طلبت)
  Future<UserCredential?> signInAnonymously() async {
    try {
      UserCredential credential = await _auth.signInAnonymously();
      return credential;
    } catch (e) {
      print("خطأ في تسجيل الدخول المجهول: $e");
      return null;
    }
  }

  // 2. تسجيل الخروج مع تحويل الحالة لـ "غير متصل"
  Future<void> signOut() async {
    try {
      if (currentUser != null) {
        // تحديث الحالة قبل الخروج مباشرة
        await _dbService.updateOnlineStatus(currentUser!.uid, false);
      }
      await _auth.signOut();
    } catch (e) {
      print("خطأ أثناء تسجيل الخروج: $e");
    }
  }
}

// --- خدمة قاعدة البيانات (Database) ---
class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 1. حفظ بيانات المستخدم لأول مرة (تلقائياً)
  Future<void> saveUser(UserModel user) async {
    await _db
        .collection('users')
        .doc(user.uid)
        .set(user.toMap(), SetOptions(merge: true));
  }

  // 2. تحديث حالة الاتصال (Online/Offline)
  Future<void> updateOnlineStatus(String uid, bool isOnline) async {
    try {
      await _db.collection('users').doc(uid).update({
        'isOnline': isOnline,
        'lastSeen': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print("خطأ في تحديث الحالة: $e");
    }
  }

  // 3. إرسال رسالة (Real-time Sync)
  Future<void> sendMessage(MessageModel message) async {
    final chatRoomId = getChatRoomId(message.senderId, message.receiverId);

    // مرجع للرسالة الجديدة
    final messageRef = _db
        .collection('chats')
        .doc(chatRoomId)
        .collection('messages')
        .doc();

    final msgData = message.toMap();
    msgData['messageId'] = messageRef.id;
    msgData['timeSent'] =
        FieldValue.serverTimestamp(); // توقيت السيرفر لضمان المزامنة

    // تحديث "غرفة الدردشة" لكي تظهر في قائمة المحادثات الأخيرة
    await _db.collection('chats').doc(chatRoomId).set({
      'participants': [message.senderId, message.receiverId],
      'lastMessage': message.text,
      'lastTime': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // حفظ الرسالة الفعلية
    await messageRef.set(msgData);
  }

  // 4. جلب الرسائل (Stream) - لجعل الشات "حي" وتلقائي
  Stream<List<MessageModel>> getMessages(String currentId, String otherId) {
    final chatRoomId = getChatRoomId(currentId, otherId);

    return _db
        .collection('chats')
        .doc(chatRoomId)
        .collection('messages')
        .orderBy('timeSent', descending: false)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => MessageModel.fromMap(doc.data()))
              .toList();
        });
  }

  // 5. جلب كل المستخدمين (باستثناء الحالي) ليظهروا تلقائياً
  Stream<List<UserModel>> getUsers() {
    return _db.collection('users').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => UserModel.fromMap(doc.data())).toList();
    });
  }

  // دالة مساعدة لتوحيد معرف الغرفة بين أي مستخدمين
  String getChatRoomId(String a, String b) {
    List<String> ids = [a, b];
    ids.sort(); // الترتيب الأبجدي يضمن ثبات الـ ID للطرفين
    return ids.join("_");
  }
}
