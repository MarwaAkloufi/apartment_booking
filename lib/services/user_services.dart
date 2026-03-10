import 'package:apartment_booking_application/constant.dart';
import 'package:dio/dio.dart';

import '../models/user_model.dart';

class UserServices {
  static final Dio _dio = Dio()..options.headers = {'Accept': 'application/json'};

  static Future<bool> createOne({
    required UserModel newuser,
    required String tempToken,
    required String role,
  }) async {
    try {
      FormData formData = FormData.fromMap({
        "temp_token": tempToken,
        "first_name": newuser.firstName,
        "last_name": newuser.lastName,
        "birth_date": newuser.birthDate,
        "role": role,
        "profile_image": await MultipartFile.fromFile(newuser.profileImage!.path),
        "id_image": await MultipartFile.fromFile(newuser.idImage!.path),
      });

      final response = await _dio.post(
        '$baseUrl/complete-profile',
        data: formData,
        options: Options(
          validateStatus: (s) => true,
          headers: {
            'Accept': 'application/json',
            // Content-Type will be set automatically for FormData
          },
        ),
      );

      print('Create Profile STATUS CODE: ${response.statusCode}');
      print('Create Profile RESPONSE: ${response.data}');

      return response.statusCode == 201;
    } catch (e) {
      print('Create Profile ERROR: $e');
      if (e is DioException) {
        print('DioException type: ${e.type}');
        print('DioException message: ${e.message}');
        print('Response data: ${e.response?.data}');
        print('Response status: ${e.response?.statusCode}');
      }
      return false;
    }
  }

  static Future<int?> signupPhone(String phone) async {
    final res = await _dio.post(
      '$baseUrl/signup/phone',
      data: {"phone": phone},
      options: Options(validateStatus: (_) => true, headers: {'Content-Type': 'application/json'}),
    );

    print('STATUS CODE: ${res.statusCode}');
    print('RESPONSE DATA: ${res.data}');

    return res.statusCode == 201 ? res.data['pending_user_id'] : null;
  }

  static Future<String?> verifyOtp({required int pendingUserId, required String otp}) async {
    final res = await _dio.post(
      '$baseUrl/verify-phone-otp',
      data: {"pending_user_id": pendingUserId, "otp": otp},
      options: Options(validateStatus: (_) => true, headers: {'Content-Type': 'application/json'}),
    );

    if (res.statusCode == 200) {
      return res.data['temp_token'];
    }
    return null;
  }
}
