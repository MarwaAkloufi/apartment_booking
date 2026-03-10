import 'package:apartment_booking_application/constant.dart';
import 'package:apartment_booking_application/models/apartment_model.dart';
import '../helper/api.dart';
class SearchService {

  Future<List<ApartmentModel>> searchByCity(String city) async {
    try {
      print('🔍 بدء البحث الكامل عن: "$city"');

      if (city.trim().isEmpty) return [];

      // ◀️◀️◀◀◀ 1. أولاً: جيب القائمة الأساسية
      final basicResponse = await Api().get(
        url: '$baseUrl/allApartments',
        queryParams: {},
        token: null,
      );

      if (basicResponse is! List) {
        print('❌ الرد مش قائمة');
        return [];
      }

      print('📦 عدد الشقق الأساسية: ${basicResponse.length}');

      List<ApartmentModel> filteredApartments = [];

      // ◀️◀️◀◀◀ 2. فلترة حسب المدينة أولاً
      for (var basicData in basicResponse) {
        try {
          final basicApartment = ApartmentModel.fromBasicJson(basicData);

          if (basicApartment.city.toLowerCase().contains(city.toLowerCase())) {
            filteredApartments.add(basicApartment);
            print('📍 مطابقة: ${basicApartment.id} - ${basicApartment.city}');
          }
        } catch (e) {
          print('❌ خطأ في تحويل أساسي: $e');
        }
      }

      print('🎯 عدد المطابقات بعد الفلترة: ${filteredApartments.length}');

      // ◀️◀️◀◀◀ 3. الآن جيب التفاصيل الكاملة لكل شقة
      List<ApartmentModel> fullResults = [];

      for (var basicApartment in filteredApartments) {
        try {
          print('\n🔍 جلب تفاصيل الشقة ${basicApartment.id}...');

          final detailsResponse = await Api().get(
            url: '$baseUrl/ApartmentDetails',
            queryParams: {'apartment_id': basicApartment.id.toString()},
          );

          print('✅ تم جلب التفاصيل');

          ApartmentModel fullApartment;

          if (detailsResponse is Map) {
            // ◀️◀️◀◀◀ المهم: استخدمي fromDetailsJson!
            final detailsData = Map<String, dynamic>.from(detailsResponse);

            // تأكدي من الـ ID
            detailsData['id'] = basicApartment.id;

            fullApartment = ApartmentModel.fromDetailsJson(detailsData);

            // ◀️◀️◀◀◀ للتأكد من البيانات
            print('   💰 السعر: ${fullApartment.pricePerMonth}\$');
            print('   🏠 الغرف: ${fullApartment.numberOfRooms}');
            print('   🛀 الحمامات: ${fullApartment.bathrooms}');

          } else {
            print('⚠️ بيانات التفاصيل غير متوقعة');
            fullApartment = basicApartment;
          }

          fullResults.add(fullApartment);

        } catch (e) {
          print('❌ خطأ في جلب تفاصيل ${basicApartment.id}: $e');
          fullResults.add(basicApartment);
        }

        // انتظري شوي بين الطلبات
        await Future.delayed(Duration(milliseconds: 30));
      }

      print('✅ البحث انتهى: ${fullResults.length} شقة ببيانات كاملة');
      return fullResults;

    } catch (e) {
      print('❌ خطأ كامل في البحث: $e');
      return [];
    }
  }
}