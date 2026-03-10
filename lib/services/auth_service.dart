import 'package:apartment_booking_application/constant.dart';
import 'package:apartment_booking_application/services/storage_service.dart';
import 'package:dio/dio.dart';

class AuthService {
  static final Dio _dio = Dio()..options.headers = {'Accept': 'application/json'};

  // تسجيل الدخول
  static Future<Map<String, dynamic>?> login({
    required String phone,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '$baseUrl/login',
        data: {"phone": phone, "password": password},
        options: Options(
          validateStatus: (_) => true,
          headers: {'Content-Type': 'application/json'},
        ),
      );

      print('Login STATUS CODE: ${response.statusCode}');
      print('Login RESPONSE: ${response.data}');

      if (response.statusCode == 200) {
        final data = response.data;

        // حفظ البيانات محلياً
        await StorageService.saveUserData(userData: data['user'], token: data['access_token']);

        return data;
      }
      return null;
    } catch (e) {
      print('Login ERROR: $e');
      return null;
    }
  }

  // تسجيل الخروج
  static Future<bool> logout() async {
    try {
      final token = await StorageService.getToken();

      if (token != null) {
        await _dio.post(
          '$baseUrl/logout',
          options: Options(
            validateStatus: (_) => true,
            headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
          ),
        );
      }

      // مسح البيانات المحلية
      await StorageService.clearUserData();
      return true;
    } catch (e) {
      print('Logout ERROR: $e');
      // حتى لو فشل الطلب، امسح البيانات المحلية
      await StorageService.clearUserData();
      return true;
    }
  }

  // التحقق من صحة التوكن
  static Future<bool> validateToken() async {
    try {
      final token = await StorageService.getToken();

      if (token == null) return false;

      final response = await _dio.get(
        '$baseUrl/user',
        options: Options(
          validateStatus: (_) => true,
          headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode == 200) {
        // تحديث بيانات المستخدم
        await StorageService.saveUserData(userData: response.data, token: token);
        return true;
      } else if (response.statusCode == 401) {
        // التوكن منتهي الصلاحية أو غير صالح
        print('Token expired or invalid');
        await StorageService.clearUserData();
        return false;
      } else {
        // خطأ آخر في الخادم - لا نمسح البيانات
        print('Server error during token validation: ${response.statusCode}');
        throw Exception('Server error');
      }
    } catch (e) {
      print('Token validation ERROR: $e');
      // لا نمسح البيانات في حالة خطأ الشبكة
      throw e;
    }
  }

  // الحصول على المستخدم الحالي
  static Future<Map<String, dynamic>?> getCurrentUser() async {
    return await StorageService.getUserData();
  }

  // الحصول على التوكن الحالي
  static Future<String?> getCurrentToken() async {
    return await StorageService.getToken();
  }

  // التحقق من حالة تسجيل الدخول محلياً فقط (بدون التحقق من الخادم)
  static Future<bool> isLoggedInLocally() async {
    final isLoggedIn = await StorageService.isLoggedIn();
    final token = await StorageService.getToken();
    final userData = await StorageService.getUserData();

    print('🔍 Checking local login status:');
    print('🔍 isLoggedIn: $isLoggedIn');
    print('🔍 token: ${token != null ? "exists" : "null"}');
    print('🔍 userData: ${userData != null ? "exists" : "null"}');

    final result = isLoggedIn && token != null && userData != null;
    print('🔍 Final result: $result');

    return result;
  }

  // التحقق من حالة تسجيل الدخول
  static Future<bool> isLoggedIn() async {
    final isLoggedIn = await StorageService.isLoggedIn();
    final token = await StorageService.getToken();

    // إذا لم يكن هناك بيانات محفوظة، المستخدم غير مسجل دخول
    if (!isLoggedIn || token == null) return false;

    // التحقق من صحة التوكن (اختياري - فقط إذا كان هناك اتصال)
    try {
      return await validateToken();
    } catch (e) {
      // في حالة فشل التحقق (مثل عدم وجود إنترنت)، اعتبر المستخدم مسجل دخول محلياً
      print('Token validation failed, using local data: $e');
      return true; // اعتماد على البيانات المحلية
    }
  }

  // تحديث بيانات المستخدم
  static Future<void> updateUserData(Map<String, dynamic> userData) async {
    final token = await StorageService.getToken();
    if (token != null) {
      await StorageService.saveUserData(userData: userData, token: token);
    }
  }
}
