import 'package:apartment_booking_application/services/storage_service.dart';
import 'package:apartment_booking_application/services/user_service2.dart';
import 'package:bloc/bloc.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../../constant.dart';
import '../../services/api_auth.dart';
import 'login_otp_state.dart';

class LoginOtpCubit extends Cubit<LoginOtpState> {
  LoginOtpCubit() : super(LoginOtpInitial());

  final ApiAuth _api = ApiAuth();

  Future<void> login({required String phone, required String otp}) async {
    emit(LoginOtpLoading());

    try {
      final data = await _api.post(
        url: '$baseUrl/login/verify-otp',
        body: {'phone': phone, 'otp': otp},
      );

      print('Login OTP Response: $data');

      if (data['access_token'] != null && data['user'] != null) {
        await StorageService.saveUserData(userData: data['user'], token: data['access_token']);

        print('User data saved locally');
        print('Token: ${data['access_token']}');
        print('User: ${data['user']}');
      }

      emit(LoginOtpSuccess());

      _saveUserSideEffects(data);
    } catch (e) {
      print('Login OTP Error: $e');
      emit(LoginOtpFailure(e.toString()));
    }
  }

  Future<void> _saveUserSideEffects(dynamic data) async {
    try {
      String accessToken = data['access_token'];
      print('Token: $accessToken');

      final fcmToken = await FirebaseMessaging.instance.getToken();
      await UserService2.saveUserData(data, fcmToken ?? "", accessToken);
      await UserService2.updateUserInFirestore();
    } catch (e) {
      print('⚠️ Firebase error (ignored): $e');
    }
  }
}
