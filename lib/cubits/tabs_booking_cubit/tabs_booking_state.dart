import '../../models/booking_model.dart';

abstract class TabsBookingState {
  List<BookingModel> get bookings => [];
}

class TabsBookingInitial extends TabsBookingState {}

class TabsBookingLoaded extends TabsBookingState {
  final List<BookingModel> bookings;
  TabsBookingLoaded(this.bookings);
}

class TabsBookingChanged extends TabsBookingState {
  final int tabIndex;
  final List<BookingModel> bookings;
  TabsBookingChanged(this.tabIndex, this.bookings);
}

class TabsBookingError extends TabsBookingState {
  final String message;
  TabsBookingError(this.message);
}