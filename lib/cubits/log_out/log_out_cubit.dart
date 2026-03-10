import 'package:apartment_booking_application/services/api_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../constant.dart';
import '../../services/user_service2.dart';
import 'log_out_state.dart';
class LogoutCubit extends Cubit<LogoutState> {
  LogoutCubit() : super(LogoutInitial());

  final ApiAuth _api = ApiAuth();
  logout({required BuildContext context}) async {
    emit(LogoutLoading());
    try {
      final user = await UserService2.getCurrentUser();
      final accessToken = user["token"];

      var data = await _api.post(
        url: '$baseUrl/logout',
        token: accessToken,
      );

      emit(LogoutSuccess());
    } catch (e) {
      emit(LogoutFailure(e.toString()));
    }
  }
}
