
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/apartment_model.dart';
import '../../services/map_service.dart';


class MapCubit extends Cubit<List<ApartmentModel>> {
  final MapService _mapService = MapService();

  MapCubit() : super([]);

  Future<void> loadApartmentsFromApi() async {
    try {
      emit([]); // إظهار تحميل

      final apartments = await _mapService.fetchAllApartmentsForMap();

      if (apartments.isEmpty) {
        print('⚠️ لا توجد شقق للعرض');
        emit([]);
      } else {
        print('✅ تم تحميل ${apartments.length} شقة بنجاح');
        emit(apartments);
      }
    } catch (e) {
      print('❌ خطأ في تحميل الشقق: $e');
      emit([]);
    }
  }

  void filterByCity(String city) {
    final currentApartments = state;
    final filtered = _mapService.filterByCity(currentApartments, city);
    emit(filtered);
  }

  void resetFilter() {
    loadApartmentsFromApi();
  }
}