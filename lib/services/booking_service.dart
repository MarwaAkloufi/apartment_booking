import 'package:dio/dio.dart';
import '../constant.dart';
import 'storage_service.dart';

class BookingService {
  final Dio _dio;

  BookingService({Dio? dio}) : _dio = dio ?? Dio();

  Future<String> getToken() async {
    final token = await StorageService.getToken();
    return token ?? "";
  }

  Future<void> _applyAuthToken() async {
    final token = await getToken();
    if (token.isNotEmpty) {
      _dio.options.headers['Authorization'] = 'Bearer $token';
      _dio.options.headers['Accept'] = 'application/json';
      _dio.options.headers['Content-Type'] = 'application/json';

      print('🔑 Token applied to booking request: $token');
    } else {
      print('⚠️ No token found for booking request');
    }
  }

  // تحويل YYYY-MM-DD إلى dd-MM-yyyy (الباكند وقت الإنشاء بدو هيك)
  String toDdMmYyyy(String yyyyMmDd) {
    final parts = yyyyMmDd.split('-');
    if (parts.length == 3) {
      final y = parts[0];
      final m = parts[1].padLeft(2, '0');
      final d = parts[2].padLeft(2, '0');
      return '$d-$m-$y';
    }
    return yyyyMmDd;
  }

  Future<Map<String, dynamic>> createBooking({
    required int apartmentId,
    required String startDateDdMmYyyy,
    required String endDateDdMmYyyy,
  }) async {
    await _applyAuthToken();

    print('📅 Creating booking:');
    print('📅 Apartment ID: $apartmentId');
    print('📅 Start Date: $startDateDdMmYyyy');
    print('📅 End Date: $endDateDdMmYyyy');

    final res = await _dio.post(
      '$baseUrl/bookings',
      queryParameters: {
        'apartment_id': apartmentId,
        'start_date': startDateDdMmYyyy,
        'end_date': endDateDdMmYyyy,
      },
      options: Options(
        validateStatus:
            (status) => status != null && (status == 200 || status == 201 || status == 409),
      ),
    );

    print('📅 Booking response status: ${res.statusCode}');
    print('📅 Booking response data: ${res.data}');

    if (res.data == null || res.data is! Map<String, dynamic>) {
      throw Exception("الرد من السيرفر غير صالح");
    }

    return res.data as Map<String, dynamic>;
  }

  /// 🟠 تعديل حجز
  /// الباكند بيرجع: { "message": "...", "booking": { ... } }
  Future<Map<String, dynamic>> updateBooking({
    required int bookingId,
    String? startDateDdMmYyyy,
    String? endDateDdMmYyyy,
    int? apartmentId,
  }) async {
    await _applyAuthToken();

    final params = <String, dynamic>{
      'booking_id': bookingId,
      if (apartmentId != null) 'apartment_id': apartmentId,
      if (startDateDdMmYyyy != null) 'start_date': startDateDdMmYyyy,
      if (endDateDdMmYyyy != null) 'end_date': endDateDdMmYyyy,
    };

    print('🔄 Updating booking with params: $params');

    final res = await _dio.post('$baseUrl/update-booking', queryParameters: params);

    print('🔄 Update booking response: ${res.data}');

    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> cancelBooking({required int bookingId}) async {
    await _applyAuthToken();

    print('❌ Canceling booking ID: $bookingId');

    final res = await _dio.post('$baseUrl/bookings/cancel', queryParameters: {'id': bookingId});

    print('❌ Cancel booking response: ${res.data}');

    return res.data as Map<String, dynamic>;
  }
}
