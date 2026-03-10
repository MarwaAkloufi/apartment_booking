import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/booking_model.dart';
import '../../services/tabs_booking_service.dart';
import 'tabs_booking_state.dart';

class TabsBookingCubit extends Cubit<TabsBookingState> {
  final TabsBookingService service;

  TabsBookingCubit(this.service) : super(TabsBookingInitial());

  Future<void> fetchBookings() async {
    try {
      service.setToken();
      final bookings = await service.getAllBookings();
      emit(TabsBookingLoaded(bookings));
    } catch (e) {
      emit(TabsBookingError("فشل في جلب الحجوزات: $e"));
    }
  }

  void changeTab(int index) {
    if (state is TabsBookingLoaded) {
      final bookings = (state as TabsBookingLoaded).bookings;
      List<BookingModel> filtered;

      switch (index) {
        case 0: // الحالية
          filtered = service.filterBookings(bookings, "pending");
          break;
        case 1: // السابقة
          filtered = service.filterBookings(bookings, "approved");
          break;
        case 2: // الملغية
          filtered = service.filterBookings(bookings,"canceled");
          break;
        default:
          filtered = bookings;
      }

      emit(TabsBookingChanged(index, filtered));
    }
  }
}