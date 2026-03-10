import 'package:bloc/bloc.dart';
import 'package:apartment_booking_application/constant.dart';

import '../../services/api_auth.dart';
import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit() : super(LoginInitial());
  final ApiAuth _api = ApiAuth();

  login({required String phone}) async {
    emit(LoginLoading());
    try {
      var data = await _api.post(url: '$baseUrl/login', body: {'phone': phone});
      print(data);
      emit(LoginSuccess());
    } catch (e) {
      emit(LoginFailure(e.toString()));
    }
  }
}
