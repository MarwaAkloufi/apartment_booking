import 'package:cloud_firestore/cloud_firestore.dart';
import './user_service2.dart';
import './notification_service.dart';

class ChatService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ============================
  // 1) إنشاء أو جلب محادثة
  // ============================
  static Future<String> getOrCreateChat({
    required String tenantId,
    required String ownerId,
    required String apartmentId,
    required String apartmentTitle,
  }) async {
    try {
      final chatId = _generateChatId(tenantId, ownerId, apartmentId);

      final chatDoc = await _firestore.collection('chats').doc(chatId).get();

      // جلب بيانات المستأجر والمالك من Firestore
      final tenantData = await _firestore.collection('users').doc(tenantId).get();
      final ownerData = await _firestore.collection('users').doc(ownerId).get();

      final tenantName = tenantData.data()?['name'] ?? 'مستأجر';
      final ownerRealName = ownerData.data()?['name'] ?? 'مالك';
      final ownerName= "$ownerRealName (owner)";

      if (!chatDoc.exists) {
        await _firestore.collection('chats').doc(chatId).set({
          'id': chatId,
          'participants': [tenantId, ownerId],
          'participantNames': {
            tenantId: tenantName,
            ownerId: ownerName,
          },
          'apartmentId': apartmentId,
          'apartmentTitle': apartmentTitle,
          'createdAt': FieldValue.serverTimestamp(),
          'lastUpdated': FieldValue.serverTimestamp(),
          'lastMessage': '',
          'lastMessageTime': FieldValue.serverTimestamp(),
          'lastMessageSender': '',
          'lastMessageSenderId': '',
          'unreadCount': {
            tenantId: 0,
            ownerId: 0,
          },
        });

        // إرسال إشعار للمالك
        final ownerToken = ownerData.data()?['fcmToken'];
        if (ownerToken != null) {
          await NotificationService.sendMessageNotification(
            token: ownerToken,
            title: "محادثة جديدة",
            body: "$tenantName بدأ محادثة حول $apartmentTitle",
            chatId: chatId,
            apartmentId: apartmentId,
          );
        }
      }

      return chatId;
    } catch (e) {
      print("❌ خطأ في إنشاء المحادثة: $e");
      rethrow;
    }
  }

  // ============================
  // 2) إرسال رسالة
  // ============================
  static Future<void> sendMessage({
    required String chatId,
    required String text,
    required String receiverId,
    required String apartmentId,
    required String apartmentTitle,
  }) async {
    try {
      final currentUser = await UserService2.getCurrentUser();
      final senderId = currentUser["id"];
      final senderName = currentUser["name"];

      // جلب بيانات المستقبل
      final receiverData = await _firestore.collection('users').doc(receiverId).get();
      final receiverName = receiverData.data()?['name'] ?? 'مستخدم';
      final receiverToken = receiverData.data()?['fcmToken'];

      // حفظ الرسالة
      final messageData = {
        'text': text,
        'senderId': senderId,
        'senderName': senderName,
        'receiverId': receiverId,
        'receiverName': receiverName,
        'chatId': chatId,
        'apartmentId': apartmentId,
        'apartmentTitle': apartmentTitle,
        'timestamp': FieldValue.serverTimestamp(),
        'isRead': false,
      };

      await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .add(messageData);

      // تحديث المحادثة
      await _firestore.collection('chats').doc(chatId).update({
        'lastMessage': text,
        'lastMessageTime': FieldValue.serverTimestamp(),
        'lastMessageSender': senderName,
        'lastMessageSenderId': senderId,
        'lastUpdated': FieldValue.serverTimestamp(),
        'unreadCount.$receiverId': FieldValue.increment(1),
      });


      // إرسال إشعار
      if (receiverToken != null) {
        await NotificationService.sendMessageNotification(
          token: receiverToken,
          title: "رسالة جديدة من $senderName",
          body: text,
          chatId: chatId,
          apartmentId: apartmentId,
        );
      }
    } catch (e) {
      print("❌ خطأ في إرسال الرسالة: $e");
      rethrow;
    }
  }

  // ============================
  // 3) جلب المحادثات
  // ============================
  static Stream<List<Map<String, dynamic>>> getUserConversations(String userId) {
    return _firestore
        .collection('chats')
        .where('participants', arrayContains: userId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();

        final otherId = (data['participants'] as List)
            .firstWhere((id) => id != userId);

        final unread = (data['unreadCount']?[userId] ?? 0);

        return {
          'id': doc.id,
          ...data,
          'otherParticipantId': otherId,
          'myUnreadCount': unread,
        };
      }).toList();
    });
  }

  // ============================
  // 4) جلب رسائل محادثة
  // ============================
  static Stream<List<Map<String, dynamic>>> getChatMessages(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp')
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => doc.data()).toList());
  }

  // ============================
  // 5) تحديث الرسائل كمقروءة
  // ============================
  static Future<void> markMessagesAsRead(String chatId, String userId) async {
    try {
      final unreadMessages = await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .where('receiverId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      final batch = _firestore.batch();

      for (var doc in unreadMessages.docs) {
        batch.update(doc.reference, {'isRead': true});
      }

      batch.update(_firestore.collection('chats').doc(chatId), {
        'unreadCount.$userId': 0,
      });

      await batch.commit();
    } catch (e) {
      print("⚠️ خطأ في تحديث الرسائل كمقروءة: $e");
    }
  }

  // ============================
  // 6) حذف محادثة
  // ============================
  static Future<void> deleteConversation(String chatId) async {
    try {
      final messages = await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .get();

      final batch = _firestore.batch();

      for (var doc in messages.docs) {
        batch.delete(doc.reference);
      }

      batch.delete(_firestore.collection('chats').doc(chatId));

      await batch.commit();
    } catch (e) {
      print("❌ خطأ في حذف المحادثة: $e");
    }
  }

  // ============================
  // 7) دوال مساعدة
  // ============================
  static String _generateChatId(String tenantId, String ownerId, String apartmentId) {
    final list = [tenantId, ownerId]..sort();
    return "chat_${apartmentId}_${list.join('_')}";
  }
}
