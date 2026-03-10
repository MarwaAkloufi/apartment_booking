import 'package:apartment_booking_application/models/apartment_model.dart';
import 'package:apartment_booking_application/models/filter_model.dart';

class FilterService {

  List<ApartmentModel> filterApartments({
    required List<ApartmentModel> apartments,
    required FilterModel filters,
  }) {

    if (!filters.hasFilters) {
      return apartments;
    }

    List<ApartmentModel> filtered = List.from(apartments);

    // 1. فلترة السعر
    if (filters.minPrice != null) {
      filtered = filtered.where((apt) => apt.pricePerMonth >= filters.minPrice!).toList();
    }

    if (filters.maxPrice != null) {
      filtered = filtered.where((apt) => apt.pricePerMonth <= filters.maxPrice!).toList();
    }

    if (filters.neighborhood != null && filters.neighborhood!.isNotEmpty) {
    for (var apt in filtered) {
    print('   - ${apt.id}: ${apt.neighborhood}');
    }

    filtered = filtered.where((apt) {
    String aptNeighborhood = apt.neighborhood?.trim().toLowerCase() ?? '';
    String searchNeighborhood = filters.neighborhood!.trim().toLowerCase();

    bool matches = aptNeighborhood.contains(searchNeighborhood) ||
    searchNeighborhood.contains(aptNeighborhood) ||
    aptNeighborhood.split(' ').any((word) => word.startsWith(searchNeighborhood)) ||
    searchNeighborhood.split(' ').any((word) => word.startsWith(aptNeighborhood));

    if (!matches) {
    print(' ${apt.id}: الحي "${apt.neighborhood}" لا يحتوي على "${filters.neighborhood}"');
    } else {
    print('${apt.id}: الحي "${apt.neighborhood}" يطابق "${filters.neighborhood}"');
    }

    return matches;
    }).toList();

    }






    ////////////////////////////////////////////////// 3. فلترة المساحة
    if (filters.minArea != null) {
      filtered = filtered.where((apt) => apt.area >= filters.minArea!).toList();
      print('📏 فلترة بالمساحة: ${filters.minArea}+m² (بقي ${filtered.length})');
    }

    // 4. فلترة عدد الغرف
    if (filters.minRooms != null) {
      filtered = filtered.where((apt) => apt.numberOfRooms >= filters.minRooms!).toList();
      print('🚪 فلترة بالغرف: ${filters.minRooms}+ (بقي ${filtered.length})');
    }

    // 5. فلترة الحمامات
    if (filters.minBathrooms != null) {
      filtered = filtered.where((apt) => apt.bathrooms >= filters.minBathrooms!).toList();
      print('🛀 فلترة بالحمامات: ${filters.minBathrooms}+ (بقي ${filtered.length})');
    }

    // 6. فلترة الميزات (الأهم!)
    if (filters.features.isNotEmpty) {
      for (var feature in filters.features) {
        filtered = filtered.where((apt) =>
            apt.features.any((aptFeature) =>
                aptFeature.toLowerCase().contains(feature.toLowerCase())
            )
        ).toList();
        print('⭐ فلترة بالميزة "$feature" (بقي ${filtered.length})');
      }
    }

    print('✅ الفلترة انتهت: ${filtered.length} من أصل ${apartments.length} شقة');
    return filtered;
  }
}