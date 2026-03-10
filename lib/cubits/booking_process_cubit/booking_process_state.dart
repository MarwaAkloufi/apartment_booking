
import '../../models/apartment_model.dart';

abstract class BookingProcessState {}

class BookingProcessInitial extends BookingProcessState {}

class BookingProcessLoading extends BookingProcessState {}

class BookingProcessUpdated extends BookingProcessState {
  final DateTime? startDateBooking;
  final DateTime? endDateBooking;
  BookingProcessUpdated({this.startDateBooking, this.endDateBooking});
}

class BookingProcessSuccess extends BookingProcessState {
  final ApartmentModel? apartment;
  final DateTime? startDateBooking;
  final DateTime? endDateBooking;
  final String message;
  final int? bookingId;

  final String? renterName;
  final String? renterPhone;
  final String? ownerName;
  final String? ownerPhone;
  final String? apartmentTitle;
  final int? numberOfDays;
  final String? totalPrice;

  BookingProcessSuccess({
    this.apartment,
    this.startDateBooking,
    this.endDateBooking,
    required this.message,
    this.bookingId,
    this.renterName,
    this.renterPhone,
    this.ownerName,
    this.ownerPhone,
    this.apartmentTitle,
    this.numberOfDays,
    this.totalPrice,
  });
}

class BookingProcessError extends BookingProcessState {
  final String message;
  BookingProcessError(this.message);
}

class BookingProcessCancelled extends BookingProcessState {
  final String message;
  final int? bookingId;
  BookingProcessCancelled(this.message, {this.bookingId});
}