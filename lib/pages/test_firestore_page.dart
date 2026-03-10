import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/notification_service.dart';

import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../services/user_service2.dart';

class NotificationTestPage extends StatelessWidget {
  const NotificationTestPage({super.key});

  Future<void> sendTestNotification() async {
    final user = await UserService2.getCurrentUser();

    final userId = user["id"]?.toString();
    final userToken = user["fcmToken"];

    if (userId == null || userToken == null) {
      print("❌ userId أو fcmToken غير موجودين داخل UserService2");
      return;
    }

    await NotificationService.sendBookingRejected(
      userId: userId,
      apartmentTitle: "دمشق",
      token: userToken,
    );

    print("📩 تم إرسال الإشعار التجريبي باستخدام بيانات UserService2");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("تجربة الإشعارات")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: sendTestNotification,
              child: const Text("إرسال إشعار باستخدام بيانات UserService2"),
            ),
          ],
        ),
      ),
    );
  }
}
