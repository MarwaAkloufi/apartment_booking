import 'package:flutter/material.dart';

import '../models/pending_booking_model.dart';
class BookingRequestCard extends StatelessWidget {
  final PendingBooking booking;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const BookingRequestCard({
    super.key,
    required this.booking,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: const Color.fromARGB(255, 234, 248, 255),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              booking.tenantName,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(booking.apartmentAddress),

            const SizedBox(height: 8),
            Row(
              children: [
                ElevatedButton(
                  onPressed: onApprove,
                  child: const Text('approve'),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: onReject,
                  child: const Text('reject'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}