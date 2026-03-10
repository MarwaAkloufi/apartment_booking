import 'package:apartment_booking_application/services/booking_service_owner.dart';
import 'package:flutter/material.dart';

import '../models/pending_booking_model.dart';
import '../services/notification_service.dart';
import 'booking_request.dart';
class NewBookingList extends StatefulWidget {
  const NewBookingList({super.key});

  @override
  State<NewBookingList> createState() => _NewBookingListState();
}

class _NewBookingListState extends State<NewBookingList> {
  late Future<List<PendingBooking>> _futureBookings;

  @override
  void initState() {
    super.initState();
    _futureBookings = BookingServiceOwner().getPendingBookings();
  }

  void _reload() {
    setState(() {
      _futureBookings = BookingServiceOwner().getPendingBookings();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: FutureBuilder<List<PendingBooking>>(
        future: _futureBookings,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('error: ${snapshot.error}'));
          }

          final bookings = snapshot.data!;

          if (bookings.isEmpty) {
            return const Center(child: Text('no pending booking'));
          }


          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: bookings.length,
            itemBuilder: (context, index) {
              final booking = bookings[index];

              return BookingRequestCard(
                booking: booking,
                onApprove: () async {
             final response=await BookingServiceOwner().approveBooking(booking.id);

                  final renterId=response.data["renter_id"].toString;
                  final fcmToken=response.data["fcm_token_renter"];
                  final  apartmentTitle=booking.apartmentAddress;
                  await NotificationService.sendBookingApproved(userId: renterId.toString(), apartmentTitle: apartmentTitle, token: fcmToken);



                  _reload();
                },
                onReject: () async {
                final response=await BookingServiceOwner().rejectBooking(booking.id);
                  final renterId=response.data["renter_id"].toString;
                  final fcmToken=response.data["fcm_token_renter"];
                  final  apartmentTitle=booking.apartmentAddress;
                  await NotificationService.sendBookingRejected(userId: renterId.toString(), apartmentTitle: apartmentTitle, token: fcmToken);





                  _reload();
                },
              );
            },
          );
        },
      ),
    );
  }
}