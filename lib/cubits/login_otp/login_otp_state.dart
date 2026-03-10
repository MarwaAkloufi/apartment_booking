
sealed class LoginOtpState {}

final class LoginOtpInitial extends LoginOtpState {}
final class LoginOtpLoading extends LoginOtpState {}
final class LoginOtpFailure extends LoginOtpState {
  final String errMessage;

  LoginOtpFailure(this.errMessage);
}
final class LoginOtpSuccess extends LoginOtpState {}