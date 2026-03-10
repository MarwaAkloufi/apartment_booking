import 'package:apartment_booking_application/constant.dart';
import 'package:apartment_booking_application/services/user_service2.dart';
import 'package:dio/dio.dart';

import '../models/booking_edit_model.dart';
import '../models/owner_booking_model.dart';
import '../models/pending_booking_model.dart';
import '../models/renter_model.dart';
class BookingServiceOwner {
  final Dio _dio = Dio(BaseOptions(baseUrl: '$baseUrl'));


  Future<List<PendingBooking>> getPendingBookings() async {
    final user=await UserService2.getCurrentUser();
    final acessToken=user["token"];
    final response = await _dio.get(
      '/pending-booking',
      options: Options(
        headers: {
          'Authorization': 'Bearer $acessToken',
          'Accept': 'application/json',
        },
      ),
    );

    final List list = response.data['pending_bookings'];

    return list.map((e) => PendingBooking.fromJson(e)).toList();
  }

  Future<Response> approveBooking(int bookingId) async {
    final user=await UserService2.getCurrentUser();
    final acessToken=user["token"];
 final response= await _dio.post(
      '/approve-booking',
      data: {'id': bookingId},
      options: Options(
        headers: {
          'Authorization': 'Bearer $acessToken',
          'Accept': 'application/json',
        },
      ),
    );
 return response;
  }

  Future<Response> rejectBooking(int bookingId) async {
    final user=await UserService2.getCurrentUser();
    final acessToken=user["token"];
 final response=  await _dio.post(
      '/reject-booking',
      data: {'id': bookingId},
      options: Options(
        headers: {
          'Authorization': 'Bearer $acessToken',
          'Accept': 'application/json',
        },
      ),
    );
 return response;
  }

  Future<Response> approveBookingUpdate(int bookingId) async {
    final user=await UserService2.getCurrentUser();
    final acessToken=user["token"];
 final response= await _dio.post(
      '/bookingApproveUpdate',
      data: {'id': bookingId},
      options: Options(
        headers: {
          'Authorization': 'Bearer $acessToken',
          'Accept': 'application/json',
        },
      ),
    );
    return response;
  }

  Future<Response> rejectBookingUpdate(int bookingId) async {
    final user=await UserService2.getCurrentUser();
    final acessToken=user["token"];
 final response=   await _dio.post(
      'owner/reject-booking-update',
      data: {'id': bookingId},
      options: Options(
        headers: {
          'Authorization': 'Bearer $acessToken',
          'Accept': 'application/json',
        },
      ),
    );
    return response;
  }

  Future<List<OwnerBookingModel>> getApprovedOwnerBookings() async {
    final user=await UserService2.getCurrentUser();
    final acessToken=user["token"];
    final response = await _dio.get(
      '/owner/bookings',
      options: Options(
        headers: {
          'Authorization': 'Bearer $acessToken',
          'Accept': 'application/json',
        },
      ),
    );

    final List list = response.data['owner_bookings'];

    return list.map((e) => OwnerBookingModel.fromJson(e)).toList();
  }

  Future<List<BookingEdaitModel>> getBookingUpdates() async {
    final user=await UserService2.getCurrentUser();
    final acessToken=user["token"];
    final response = await _dio.get(
      '/OwnerUpdatedBooking',
      options: Options(
        headers: {
          'Authorization': 'Bearer $acessToken',
          'Accept': 'application/json',
        },
      ),
    );

    final data = response.data;

    final List bookingsJson = data is Map && data['updated_bookings'] is List
        ? data['updated_bookings']
        : [];

    final List rentersJson = data is Map && data['renter_info'] is List
        ? data['renter_info']
        : [];

    final Map<int, RenterModel> rentersMap = {
      for (var r in rentersJson)
        if (r['booking_id'] != null) r['booking_id']: RenterModel.fromJson(r),
    };

    return bookingsJson.map<BookingEdaitModel>((b) {
      final renter =
          rentersMap[b['id']] ??
              RenterModel(
                bookingId: b['id'],
                firstName: 'Unknown',
                lastName: '',
                phone: '',
              );

      return BookingEdaitModel.fromJson(b, renter);
    }).toList();
  }
}