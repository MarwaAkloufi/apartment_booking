import 'package:apartment_booking_application/services/booking_service_owner.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../models/owner_booking_model.dart';

class OwnerBookingsScreen extends StatelessWidget {
  const OwnerBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('approved booking '),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: FutureBuilder<List<OwnerBookingModel>>(
        future: BookingServiceOwner().getApprovedOwnerBookings(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('have an error in data pending'));
          }

          final bookings = snapshot.data!;

          if (bookings.isEmpty) {
            return const Center(child: Text('no booking'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: bookings.length,
            itemBuilder: (context, index) {
              final booking = bookings[index];

              return Card(
                elevation: 3,
                color: const Color.fromARGB(255, 234, 248, 255),
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.apartmentAddress,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text('renter: ${booking.userName}'),
                      Text('phone number: ${booking.userPhone}'),

                      const SizedBox(height: 6),

                      Text(
                        'from ${booking.startDate.split("T").first} '
                            'to ${booking.endDate.split("T").first}',
                      ),

                      const SizedBox(height: 6),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('price : ${booking.totalPrice}'),
                          const Chip(
                            label: Text(
                              'approved ',
                              style: TextStyle(color: Colors.white),
                            ),
                            backgroundColor: Colors.green,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}