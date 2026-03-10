import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/apartment_model.dart';
import '../../models/booking_model.dart';
import '../../services/booking_service.dart';
import 'booking_process_state.dart';

class BookingCubit extends Cubit<BookingProcessState> {
  final BookingService _service;

  BookingCubit({BookingService? service})
      : _service = service ?? BookingService(),
        super(BookingProcessInitial());
  DateTime? startDateBooking;
  DateTime? endDateBooking;

  void setStartDateBooking(DateTime date) {
    startDateBooking = date;
    print("📅 Start date set: $startDateBooking");
    emit(BookingProcessUpdated(
      startDateBooking: startDateBooking,
      endDateBooking: endDateBooking,
    ));
  }

  void setEndDateBooking(DateTime date) {
    endDateBooking = date;
    print("📅 End date set: $endDateBooking");
    emit(BookingProcessUpdated(
      startDateBooking: startDateBooking,
      endDateBooking: endDateBooking,
    ));
  }

  Future<void> bookApartment(ApartmentModel apartment) async {
    try {

      if (startDateBooking == null || endDateBooking == null) {
        emit(BookingProcessError('الرجاء تحديد تاريخ البداية والنهاية'));
        return;
      }

      emit(BookingProcessLoading());
      print("🚀 Sending createBooking request...");

      final startStr = startDateBooking!.toLocal().toString().split(' ')[0];
      final endStr = endDateBooking!.toLocal().toString().split(' ')[0];
      final startDdMm = _service.toDdMmYyyy(startStr);
      final endDdMm = _service.toDdMmYyyy(endStr);

      final res = await _service.createBooking(
        apartmentId: apartment.id,
        startDateDdMmYyyy: startDdMm,
        endDateDdMmYyyy: endDdMm,
      );

      print("📩 Raw response (create): $res");

      if (res.containsKey('booking_summary') && res['booking_summary'] != null) {
        final summary = res['booking_summary'] as Map<String, dynamic>;
        final created = BookingModel.fromCreateJson(summary);

        emit(BookingProcessSuccess(
          apartment: apartment,
          startDateBooking: startDateBooking,
          endDateBooking: endDateBooking,
          message: res['message']?.toString() ?? 'تم إنهاء طلب الحجز بنجاح',
          bookingId: created.id,
          renterName: created.renterName,
          renterPhone: created.renterPhone,
          ownerName: created.ownerName,
          ownerPhone: created.ownerPhone,
          apartmentTitle: created.apartmentTitle,
          numberOfDays: created.numberOfDays,
          totalPrice: created.totalPrice,
        ));
      } else {
        final msg = res['message']?.toString() ?? "هذه الشقة محجوزة بالفعل";
        emit(BookingProcessError(msg));
      }
    } catch (e) {
      print("❌ Exception in bookApartment: $e");
      emit(BookingProcessError(e.toString()));
    }
  }

  Future<void> updateBooking({
    required int bookingId,
    ApartmentModel? apartment,
    DateTime? newStart,
    DateTime? newEnd,
  }) async {
    try {


      emit(BookingProcessLoading());
      print("🚀 Sending updateBooking request...");

      final startDdMm = newStart != null
          ? _service.toDdMmYyyy(newStart.toLocal().toString().split(' ')[0])
          : null;
      final endDdMm = newEnd != null
          ? _service.toDdMmYyyy(newEnd.toLocal().toString().split(' ')[0])
          : null;

      final res = await _service.updateBooking(
        bookingId: bookingId,
        apartmentId: apartment?.id,
        startDateDdMmYyyy: startDdMm,
        endDateDdMmYyyy: endDdMm,
      );

      print("📩 Raw response (update): $res");
      if (res.containsKey('booking') && res['booking'] != null) {
        final bookingJson = res['booking'] as Map<String, dynamic>;
        final updated = BookingModel.fromUpdateJson(bookingJson, apartment: apartment);

        DateTime? parsedStart;
        DateTime? parsedEnd;
        try {
          parsedStart = DateTime.parse(updated.startDate);
          parsedEnd = DateTime.parse(updated.endDate);
        } catch (_) {
          parsedStart = newStart;
          parsedEnd = newEnd;
        }

        emit(BookingProcessSuccess(
          apartment: apartment,
          startDateBooking: parsedStart,
          endDateBooking: parsedEnd,
          message: res['message']?.toString() ?? 'تم تحديث الحجز بنجاح',
          bookingId: updated.id,
          totalPrice: updated.totalPrice,
        ));
      } else {
        final msg = res['message']?.toString() ?? "فشل تعديل الحجز";
        emit(BookingProcessError(msg));
      }
    } catch (e) {
      print("❌ Exception in updateBooking: $e");
      emit(BookingProcessError(e.toString()));
    }
  }

  Future<void> cancelBooking(int bookingId) async {
    try {


      emit(BookingProcessLoading());
      print("🚀 Sending cancelBooking request...");

      final res = await _service.cancelBooking(
        bookingId: bookingId,
      );

      print("📩 Raw response (cancel): $res");

      if (res.containsKey('booking_id') || res.containsKey('status')) {
        final msg = res['message']?.toString() ?? 'تم إلغاء الحجز بنجاح';
        final returnedId = res['booking_id'];
        final parsedId = returnedId is String ? int.tryParse(returnedId) : returnedId as int?;
        emit(BookingProcessCancelled(msg, bookingId: parsedId ?? bookingId));

      } else {
        // إذا رجع بس رسالة
        final msg = res['message']?.toString() ?? "تم إلغاء الحجز";
        emit(BookingProcessCancelled(msg, bookingId: bookingId));
      }
    } catch (e) {
      print("❌ Exception in cancelBooking: $e");
      emit(BookingProcessError(e.toString()));
    }
  }
}