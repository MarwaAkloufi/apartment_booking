import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
class UserService2 {
  // حفظ بيانات المستخدم بعد تسجيل الدخول
  static Future<void> saveUserData(Map<String, dynamic> response, String fcmToken , String accessToken) async {
    final prefs = await SharedPreferences.getInstance();

    final user = response["user"];

    await prefs.setString("userId", user["id"].toString());
   print("userId ${user["id"]}");

    await prefs.setString("userName", "${user["first_name"]} ${user["last_name"]}");
    print("userName1 ${user["first_name"]} ${user["last_name"]}");

    await prefs.setString("userPhone", user["phone"] ?? "");
    print("userName2 ${user["phone"]}");

    await prefs.setString("userRole", user["role"] ?? "");
    print("userName3 ${user["role"]}");

    await prefs.setString("accessToken", accessToken?? response["access_token"] ?? "");
    print("userName4 ${accessToken}");

    await prefs.setString("fcmToken", fcmToken);
    print('((('+ response["fcmToken"] + ')))');
  }

  // جلب بيانات المستخدم
  static Future<Map<String, dynamic>> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();

    return {
      "id": prefs.getString("userId") ?? "",
      "name": prefs.getString("userName") ?? "",
      "phone": prefs.getString("userPhone") ?? "",
      "role": prefs.getString("userRole") ?? "",
      "token": prefs.getString("accessToken") ?? "",
      "fcmToken": prefs.getString("fcmToken") ?? "",
    };
  }


  static Future<void> updateUserInFirestore() async {
    final prefs = await SharedPreferences.getInstance();

    final userId = prefs.getString("userId");
    final name = prefs.getString("userName");
    final phone = prefs.getString("userPhone");
    final role = prefs.getString("userRole");
    final fcmToken = prefs.getString("fcmToken");

    if (userId == null) return;

    await FirebaseFirestore.instance.collection("users").doc(userId).set({
      "id": userId,
      "name": name,
      "phone": phone,
      "role": role,
      "fcmToken": fcmToken,
      "updatedAt": FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }





}