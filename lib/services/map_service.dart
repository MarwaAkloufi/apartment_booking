// lib/services/map_service.dart
import 'dart:math';
import 'package:latlong2/latlong.dart';
import '../constant.dart';
import '../helper/api.dart';
import '../models/apartment_model.dart';
class MapService {
  final Api _api = Api();
//  static const String baseUrl = '$baseUrl';

  static const Map<String, LatLng> syrianCities = {
    'دمشق': LatLng(33.5138, 36.2765),
    'حلب': LatLng(36.2021, 37.1343),
    'اللاذقية': LatLng(35.5175, 35.7805),
    'حمص': LatLng(34.7324, 36.7132),
    'طرطوس': LatLng(34.8950, 35.8865),
    'حماه': LatLng(35.1318, 36.7578),
    'السويداء': LatLng(32.7120, 36.5665),
    'درعا': LatLng(32.6252, 36.1060),
    'دير الزور': LatLng(35.3359, 40.1404),
    'الحسكة': LatLng(36.5072, 40.7485),
    'إدلب': LatLng(35.9312, 36.6337),
    'ريف دمشق': LatLng(33.5150, 36.2950),
  };

  /// جلب جميع الشقق مع إحداثياتها للخريطة
  Future<List<ApartmentModel>> fetchAllApartmentsForMap() async {
    try {
      print('🗺️ جلب الشقق للخريطة...');

      // 1. جلب القائمة الأساسية
      final basicResponse = await _api.get(
          url: '$baseUrl/allApartments',
          queryParams: {}
      );

      if (basicResponse is! List) {
        print('❌ الرد مش قائمة: ${basicResponse.runtimeType}');
        return [];
      }

      print('📦 عدد الشقق الأساسية: ${basicResponse.length}');
      List<ApartmentModel> allApartments = [];

      // 2. جلب تفاصيل كل شقة مع الإحداثيات
      for (var basicData in basicResponse) {
        try {
          final basicApartment = ApartmentModel.fromBasicJson(basicData);
          final apartmentId = basicApartment.id;

          print('🔍 جلب تفاصيل الشقة $apartmentId...');

          // جلب التفاصيل الكاملة (بما فيها الإحداثيات)
          final detailsResponse = await _api.get(
              url: '$baseUrl/ApartmentDetails',
              queryParams: {'apartment_id': apartmentId.toString()}
          );

          ApartmentModel fullApartment;

          if (detailsResponse is Map && detailsResponse.containsKey('data')) {
            final detailsData = detailsResponse['data'] as Map<String, dynamic>;
            detailsData['id'] = apartmentId;
            final detailsApartment = ApartmentModel.fromDetailsJson(detailsData);
            fullApartment = basicApartment.mergeWithDetails(detailsApartment);
          } else if (detailsResponse is Map) {
            final detailsData = Map<String, dynamic>.from(detailsResponse);
            detailsData['id'] = apartmentId;
            final detailsApartment = ApartmentModel.fromDetailsJson(detailsData);
            fullApartment = basicApartment.mergeWithDetails(detailsApartment);
          } else {
            fullApartment = basicApartment;
            print('⚠️ استجابة التفاصيل غير متوقعة للشقة $apartmentId');
          }

          // 3. التحقق من الإحداثيات وإصلاحها إذا لزم
          fullApartment = _ensureValidLocation(fullApartment);

          allApartments.add(fullApartment);

          print('📍 ${fullApartment.city}: '
              'lat=${fullApartment.latitude}, '
              'lng=${fullApartment.longitude}, '
              'سعر=${fullApartment.pricePerMonth}\$');

        } catch (e) {
          print('❌ خطأ في الشقة ${basicData['id']}: $e');
          continue;
        }

        // انتظار قصير بين الطلبات
        await Future.delayed(Duration(milliseconds: 50));
      }

      print('✅ تم تحضير ${allApartments.length} شقة للخريطة');
      return allApartments;

    } catch (e) {
      print('❌ خطأ في MapService: $e');
      return [];
    }
  }

  /// التأكد من وجود إحداثيات صحيحة للشقة
  ApartmentModel _ensureValidLocation(ApartmentModel apartment) {
    // إذا الإحداثيات موجودة وصحيحة
    if (apartment.latitude != null &&
        apartment.longitude != null &&
        apartment.latitude != 0.0 &&
        apartment.longitude != 0.0) {
      return apartment;
    }


// إصلاح الإحداثيات بناءً على المدينة
    final cityLocation = syrianCities[apartment.city] ?? const LatLng(33.5138, 36.2765);

    // توليد موقع عشوائي حول المدينة
    final randomLocation = _generateRandomLocation(cityLocation);

    return apartment.copyWith(
      latitude: randomLocation.latitude,
      longitude: randomLocation.longitude,
    );
  }

  /// توليد موقع عشوائي حول مركز
  LatLng _generateRandomLocation(LatLng center) {
    final random = Random();
    final latOffset = (random.nextDouble() * 0.02) - 0.01; // ±0.01 درجة
    final lngOffset = (random.nextDouble() * 0.02) - 0.01;

    return LatLng(
      center.latitude + latOffset,
      center.longitude + lngOffset,
    );
  }

  /// فلترة الشقق حسب المدينة
  List<ApartmentModel> filterByCity(List<ApartmentModel> apartments, String city) {
    return apartments.where((apt) => apt.city.contains(city)).toList();
  }

  /// فلترة الشقق حسب نطاق السعر
  List<ApartmentModel> filterByPriceRange(
      List<ApartmentModel> apartments,
      double minPrice,
      double maxPrice
      ) {
    return apartments.where((apt) =>
    apt.pricePerMonth >= minPrice && apt.pricePerMonth <= maxPrice
    ).toList();
  }
}
