import 'package:apartment_booking_application/cubits/rating/rating_state.dart';
import 'package:apartment_booking_application/services/api_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../constant.dart';
import '../../services/user_service2.dart';
import '../login_otp/login_otp_cubit.dart';

class RatingCubit extends Cubit<RatingState> {
  RatingCubit() : super(RatingInitial());

  final ApiAuth _api = ApiAuth();

  Future<void> submitRating({
    required BuildContext context,
    required int rating,
    required int bookingId,
    required int apartmentId,
    required String comment,
  }) async {

    emit(RatingLoading());
    final user=await UserService2.getCurrentUser();
    final acessToken=user["token"];
    try {
      await _api.post(
        url: '$baseUrl/reviews',
        token: acessToken,
        body: {
          'booking_id':bookingId,
          'apartment_id': apartmentId,
          'rating': rating,
          'comment': comment,

        },
      );

      emit(RatingSuccess());
    } catch (e) {
      emit(RatingFailure(e.toString()));
    }
  }
}