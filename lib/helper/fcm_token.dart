import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> getFcmToken() async {
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  String? token = await messaging.getToken();

  if (token != null) {
    print("✅ FCM Token: $token");

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("fcm_token", token);
  }
}