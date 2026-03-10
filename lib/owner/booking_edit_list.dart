import 'package:apartment_booking_application/services/booking_service_owner.dart';
import 'package:apartment_booking_application/services/notification_service.dart';
import 'package:flutter/material.dart';

import '../models/booking_edit_model.dart';
import 'booking_edit_card.dart';
class BookingEdaitList extends StatefulWidget {
  const BookingEdaitList({super.key});

  @override
  State<BookingEdaitList> createState() => _BookingEdaitListState();
}

class _BookingEdaitListState extends State<BookingEdaitList> {
  List<BookingEdaitModel> _bookings = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await BookingServiceOwner().getBookingUpdates();
    setState(() {
      _bookings = data;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_bookings.isEmpty) {
      return const Center(
        child: Text(
          'No pending booking updates',
          style: TextStyle(fontSize: 16),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _bookings.length,
        itemBuilder: (context, index) {
          final booking = _bookings[index];

          return BookingEdaitCard(
            booking: booking,
            onApprove: () async {
            final response=  await BookingServiceOwner().approveBookingUpdate(booking.id);
              /////////////////////////////
              final renterId=response.data["renter_id"].toString;
              final fcmToken=response.data["fcm_token_renter"];
              final  apartmentTitle=booking.apartmentAddress;
              await NotificationService.sendBookingModificationApproved(userId: renterId.toString(), apartmentTitle: apartmentTitle, token: fcmToken);

              ///////////////////
              setState(() {
                _bookings.removeAt(index);
              });
            },
            onReject: () async {
           final response=   await BookingServiceOwner().rejectBookingUpdate(booking.id);

              final renterId=response.data["renter_id"].toString;
              final fcmToken=response.data["fcm_token_renter"];
              final  apartmentTitle=booking.apartmentAddress;
              await NotificationService.sendBookingModificationRejected(userId: renterId.toString(), apartmentTitle: apartmentTitle, token: fcmToken);
              setState(() {
                _bookings.removeAt(index);
              });
            },
          );
        },
      ),
    );
  }
}