import '../constant.dart';
import '../helper/api.dart';
import '../models/apartment_model.dart';
import '../models/section.dart';
class ApartmentService {
  final Api _api = Api();
 // static const String baseUrl = '';

  Future<List<Section>> fetchAllApartmentsGrouped() async {
    try {
      print('🏠 جلب وتجميع الشقق...');

      // 1. جلب القائمة الأساسية
      final basicResponse = await _api.get(
          url: '$baseUrl/allApartments',
          queryParams: {}
      );

      if (basicResponse is! List) {
        return [];
      }

      print('📦 عدد الشقق الأساسية: ${basicResponse.length}');

      // 2. تحويل البيانات الأساسية
      List<ApartmentModel> basicApartments = [];
      for (var basicData in basicResponse) {
        try {
          final basicApartment = ApartmentModel.fromBasicJson(basicData);
          basicApartments.add(basicApartment);
          print('   📍 ${basicApartment.id}: ${basicApartment.city} - ${basicApartment.type}');
        } catch (e) {
          print('   ❌ خطأ في تحويل الشقة: $e');
        }
      }

      // 3. جلب التفاصيل لكل شقة
      List<ApartmentModel> fullApartments = [];

      for (var basicApartment in basicApartments) {
        try {
          print('\n🔍 جلب تفاصيل الشقة ${basicApartment.id}...');

          final detailsResponse = await _api.get(
              url: '$baseUrl/ApartmentDetails',
              queryParams: {'apartment_id': basicApartment.id.toString()}
          );

          ApartmentModel? detailsApartment;

          if (detailsResponse is Map && detailsResponse.containsKey('data')) {
            final detailsData = detailsResponse['data'] as Map<String, dynamic>;
            detailsData['id'] = basicApartment.id;
            detailsApartment = ApartmentModel.fromDetailsJson(detailsData);
          } else if (detailsResponse is Map) {
            final detailsData = Map<String, dynamic>.from(detailsResponse);
            detailsData['id'] = basicApartment.id;
            detailsApartment = ApartmentModel.fromDetailsJson(detailsData);
          } else {
            print('   ⚠️ استجابة التفاصيل غير متوقعة: ${detailsResponse.runtimeType}');
          }

          // دمج البيانات
          if (detailsApartment != null) {
            final fullApartment = basicApartment.mergeWithDetails(detailsApartment);
            fullApartments.add(fullApartment);
          } else {
            fullApartments.add(basicApartment);
            print('   ⚠️ بدون تفاصيل،');
          }

        } catch (e) {
          fullApartments.add(basicApartment);
        }
        await Future.delayed(Duration(milliseconds: 50));
      }

      return _groupByType(fullApartments);

    } catch (e) {
      return [];
    }
  }

  List<Section> _groupByType(List<ApartmentModel> apartments) {
    Map<String, List<ApartmentModel>> grouped = {};

    for (var apt in apartments) {
      String type = apt.type.isNotEmpty ? apt.type : 'عام';

      if (!grouped.containsKey(type)) {
        grouped[type] = [];
      }
      grouped[type]!.add(apt);
    }

    // تحويل إلى List<Section>
    List<Section> sections = [];
    grouped.forEach((type, list) {
      sections.add(Section(title: 'Apartment $type', apartments: list));
      print('📂 قسم "$type": ${list.length} شقة');

      for (var apt in list) {
        print('   - ${apt.id}: ${apt.pricePerMonth}\$');
      }
    });

    return sections;
  }

  // دالة  تفاصيل شقة واحدة (لصفحة التفاصيل)
  Future<ApartmentModel> getApartmentDetails(int apartmentId) async {
    try {
      // جلب البيانات الأساسية أولاً
      final basicResponse = await _api.get(
          url: '$baseUrl/allApartments',
          queryParams: {}
      );

      ApartmentModel? basicApartment;
      if (basicResponse is List) {
        for (var data in basicResponse) {
          if (data['id'] == apartmentId) {
            basicApartment = ApartmentModel.fromBasicJson(data);
            break;
          }
        }
      }

      if (basicApartment == null) {
        throw Exception('الشقة غير موجودة');
      }


      final detailsResponse = await _api.get(
          url: '$baseUrl/ApartmentDetails',
          queryParams: {'apartment_id': apartmentId.toString()}
      );

      ApartmentModel detailsApartment;
      if (detailsResponse is Map && detailsResponse.containsKey('data')) {
        final detailsData = detailsResponse['data'] as Map<String, dynamic>;
        detailsData['id'] = apartmentId;
        detailsApartment = ApartmentModel.fromDetailsJson(detailsData);
      } else {
        final detailsData = Map<String, dynamic>.from(detailsResponse);
        detailsData['id'] = apartmentId;
        detailsApartment = ApartmentModel.fromDetailsJson(detailsData);
      }
      // الدمج النهائي
      return basicApartment.mergeWithDetails(detailsApartment);

    } catch (e) {
      print('❌ خطأ في جلب تفاصيل الشقة: $e');
      rethrow;
    }
  }
}