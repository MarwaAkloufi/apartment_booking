
import 'package:apartment_booking_application/cubits/home_cubit/home_state.dart';
import 'package:apartment_booking_application/models/section.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/apartmentServices.dart';
class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this.service) : super(HomeInitialState());
  ApartmentService service;

  Future<void> loadHomeSections() async {
    emit(HomeLoadingState());

    try {
      List<Section> sections = await service.fetchAllApartmentsGrouped();

      if (sections.isEmpty) {
        emit(HomeErrorState(message: 'لا توجد شقق متاحة حالياً'));
        return;
      }

      if (sections.isNotEmpty && sections[0].apartments.isNotEmpty) {
        final firstApartment = sections[0].apartments[0];
        print('✅ أول شقة: ${firstApartment.id} - السعر: ${firstApartment.pricePerMonth}\$');
      }

      emit(HomeSuccessState(sections: sections));

    } catch (e) {
      emit(HomeErrorState(
          message: 'تعذر تحميل البيانات. تأكد من اتصال الإنترنت'
      ));
    }
  }

  Future<void> refreshData() async {
    await loadHomeSections();
  }
}