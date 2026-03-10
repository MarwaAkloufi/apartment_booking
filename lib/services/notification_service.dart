import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notification_model.dart';
import 'package:overlay_support/overlay_support.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';


class NotificationService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // مفتاح السيرفر الخاص بـ FCM (من Firebase Console)
  static const String _fcmServerKey = "YOUR_FCM_SERVER_KEY";

  static Future<void> sendPushNotification({
    required String token,
    required String title,
    required String body,
    Map<String, dynamic>? data, // ← مرنة
  }) async {
    try {
      final response = await http.post(
        Uri.parse("https://fcm.googleapis.com/fcm/send"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "key=$_fcmServerKey",
        },
        body: jsonEncode({
          "to": token,
          "notification": {
            "title": title,
            "body": body,
            "sound":"notification"
          },
          "data": {
            "click_action": "FLUTTER_NOTIFICATION_CLICK",
            ...?data, // ← دمج البيانات القادمة من الدالة المستدعية
          },
        }),
      );

      if (response.statusCode == 200) {
        print("✅ تم إرسال الإشعار عبر FCM");
      } else {
        print("❌ خطأ في إرسال الإشعار: ${response.body}");
      }
    } catch (e) {
      print("❌ Exception: $e");
    }
  }

  static Future<void> sendMessageNotification({
    required String token,
    required String title,
    required String body,
    required String chatId,
    required String apartmentId,
  }) async {
    // تخزين داخل Firestore
    await saveNotification(
      userId: "ownerId", // إذا بدك تخزني الـ ownerId مرّريه كـ data أو أضيفيه باراميتر
      title: title,
      body: body,
      type: "messageNew",
      chatId: chatId,
      apartmentId: apartmentId,
    );

    // إرسال Push Notification
    await sendPushNotification(
      token: token,
      title: title,
      body: body,
      data: {
        "chatId": chatId,
        "apartmentId": apartmentId,
        "type": "chatMessage",
      },
    );
  }
  /// -------------------------------
  /// إشعار قبول الحجز
  /// -------------------------------
  static Future<void> sendBookingApproved({
    required String userId,
    required String apartmentTitle,
    required String token,
  }) async {
    final title = "تمت الموافقة على حجزك 🎉";
    final body = "تمت الموافقة على حجزك للشقة: $apartmentTitle";

    await saveNotification(
      userId: userId,
      title: title,
      body: body,
      type: "bookingApproved",
      apartmentId: apartmentTitle,
    );

    await sendPushNotification(token: token, title: title, body: body);
  }

  /// -------------------------------
  /// إشعار رفض الحجز
  /// -------------------------------
  static Future<void> sendBookingRejected({
    required String userId,
    required String apartmentTitle,
    required String token,
  }) async {
    final title = "تم رفض حجزك ❌";
    final body = "تم رفض حجزك للشقة: $apartmentTitle";

    await saveNotification(
      userId: userId,
      title: title,
      body: body,
      type: "bookingRejected",
      apartmentId: apartmentTitle,
    );

    await sendPushNotification(token: token, title: title, body: body);
  }

  /// -------------------------------
  /// إشعار قبول تعديل الحجز
  /// -------------------------------
  static Future<void> sendBookingModificationApproved({
    required String userId,
    required String apartmentTitle,
    required String token,
  }) async {
    final title = "تمت الموافقة على تعديل حجزك ✏️";
    final body = "تمت الموافقة على تعديل حجزك للشقة: $apartmentTitle";

    await saveNotification(
      userId: userId,
      title: title,
      body: body,
      type: "bookingModificationApproved",
      apartmentId: apartmentTitle,
    );

    await sendPushNotification(token: token, title: title, body: body);
  }
  /// -------------------------------
  /// إشعار رفض تعديل الحجز
  /// -------------------------------
  static Future<void> sendBookingModificationRejected({
    required String userId,
    required String apartmentTitle,
    required String token,
  }) async {
    final title = "تم رفض تعديل حجزك ❌";
    final body = "تم رفض تعديل حجزك للشقة: $apartmentTitle";

    await saveNotification(
      userId: userId,
      title: title,
      body: body,
      type: "bookingModificationRejected",
      apartmentId: apartmentTitle,
    );

    await sendPushNotification(token: token, title: title, body: body);
  }

  /// -------------------------------
  /// تخزين إشعار داخل Firestore
  /// -------------------------------
  static Future<void> saveNotification({
    required String userId,
    required String title,
    required String body,
    required String type,
    String? chatId,
    String? apartmentId,
  }) async {
    try {
      final notificationId = _firestore.collection('notifications').doc().id;

      final notification = {
        "id": notificationId,
        "userId": userId,
        "title": title,
        "body": body,
        "type": type,
        "chatId": chatId,
        "apartmentId": apartmentId,
        "isRead": false,
        "timestamp": DateTime.now(),
      };

      await _firestore.collection('notifications')
          .doc(notificationId)
          .set(notification);

      await _updateUnreadCount(userId);

      _showOverlayNotification(
        title: title,
        message: body,
        icon: Icons.notifications,
        color: Colors.blue,
      );
    } catch (e) {
      print("❌ خطأ في تخزين الإشعار: $e");
    }
  }

  /// -------------------------------
  /// دوال مساعدة
  /// -------------------------------
  static Future<void> _updateUnreadCount(String userId) async {
    await _firestore.collection('users').doc(userId).set({
      'unreadCount': FieldValue.increment(1),
      'lastUpdated': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static void _showOverlayNotification({
    required String title,
    required String message,
    required IconData icon,
    required Color color,
  }) {
    showSimpleNotification(
      Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      subtitle: Text(
        message,
        style: const TextStyle(color: Colors.white70),
      ),
      leading: Icon(icon, color: Colors.white),
      background: color,
      position: NotificationPosition.top,
      duration: const Duration(seconds: 4),
    );
  }
  static Stream<List<AppNotification>> getUserNotifications(String userId) {
    return _firestore
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return AppNotification.fromJson(doc.data());
      }).toList();
    });
  }

  static Stream<int> getUnreadCountStream(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .snapshots()
        .map((snapshot) {
      final data = snapshot.data();
      return data?['unreadCount'] ?? 0;
    });
  }

  static Future<void> markAsRead(String notificationId) async {
    await _firestore
        .collection('notifications')
        .doc(notificationId)
        .update({'isRead': true});
  }

  static Future<void> clearReadNotifications(String userId) async {
    final query = await _firestore
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .where('isRead', isEqualTo: true)
        .get();

    final batch = _firestore.batch();
    for (final doc in query.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }



  static Future<void> resetUnreadCount(String userId) async {
    await _firestore.collection('users').doc(userId).set({
      'unreadCount': 0,
    }, SetOptions(merge: true));
  }
}
