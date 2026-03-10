import 'package:flutter/material.dart';

import '../models/booking_edit_model.dart';
class BookingEdaitCard extends StatelessWidget {
  final BookingEdaitModel booking;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const BookingEdaitCard({
    super.key,
    required this.booking,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: const Color.fromARGB(255, 234, 248, 255),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text(
              booking.renterName,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 4),
            Text(
              ' ${booking.renterPhone}',
              style: const TextStyle(color: Colors.black87),
            ),

            const Divider(height: 20),


            Text(
              booking.apartmentAddress,
              style: const TextStyle(fontSize: 14),
            ),

            const SizedBox(height: 10),


            const Text(
              'Updated booking dates',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              '${booking.startDate.toString().split(' ')[0]} → '
                  '${booking.endDate.toString().split(' ')[0]}',
            ),

            const SizedBox(height: 14),


            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: onApprove,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 199, 244, 201),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Approve'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: onReject,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Reject'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}