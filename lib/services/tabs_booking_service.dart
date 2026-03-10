import 'package:apartment_booking_application/constant.dart';
import 'package:apartment_booking_application/services/storage_service.dart';
import 'package:dio/dio.dart';

import '../../models/booking_model.dart';

class TabsBookingService {
  final Dio dio = Dio();

  TabsBookingService();

  Future<String> getToken() async {
    final token = await StorageService.getToken();
    return token ?? "";
  }

  Future<void> setToken() async {
    final token = await getToken();
    if (token.isNotEmpty) {
      dio.options.headers['Authorization'] = 'Bearer $token';
      dio.options.headers['Accept'] = 'application/json';
      dio.options.headers['Content-Type'] = 'application/json';

      print('🔑 Token applied to tabs booking request: $token');
    } else {
      print('⚠️ No token found for tabs booking request');
    }
  }

  Future<List<BookingModel>> getAllBookings() async {
    await setToken();
    try {
      final response = await dio.get(
        "$baseUrl/user/booking",
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      if (response.statusCode == 200 && response.data["all_bookings"] != null) {
        final data = response.data["all_bookings"] as List;
        return data.map((json) => BookingModel.fromAllJson(json)).toList();
      } else {
        throw Exception("فشل في جلب الحجوزات");
      }
    } catch (e) {
      throw Exception("خطأ أثناء جلب الحجوزات: $e");
    }
  }

  List<BookingModel> filterBookings(List<BookingModel> bookings, String status) {
    return bookings.where((b) => b.status.toLowerCase() == status.toLowerCase()).toList();
  }
}
