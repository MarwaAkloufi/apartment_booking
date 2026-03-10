import 'package:apartment_booking_application/constant.dart';
import 'package:apartment_booking_application/models/booking_model.dart';
import 'package:apartment_booking_application/pages/booking_summary_page.dart';
import 'package:flutter/material.dart';

import '../models/apartment_model.dart';

class CustomCardBooking extends StatelessWidget {
  final ApartmentModel apartmentModel;
  final BookingModel bookingModel;

  const CustomCardBooking({super.key, required this.apartmentModel, required this.bookingModel});

  @override
  Widget build(BuildContext context) {
    final start = bookingModel.startDate;
    final end = bookingModel.endDate;
    String imageUrl = apartmentModel.apartment_image;
    if (!imageUrl.startsWith('http')) {
      imageUrl = '$baseUrlSrorage/apartment_images/$imageUrl';
    }
    return Padding(
      padding: const EdgeInsets.all(12),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => BookingSummaryPage(booking: bookingModel)),
          );
        },
        child: Card(
          elevation: 7,
          margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: IntrinsicHeight(
            // ✅ يخلي الكارد يتكيف مع المحتوى
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch, // ✅ يمنع أي Overflow
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    bottomLeft: Radius.circular(12),
                  ),
                  child: Image.network(
                    imageUrl,
                    width: 150,
                    height: 170,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 150,
                        color: Colors.grey[300],
                        child: Icon(Icons.home, size: 50, color: Colors.grey[600]),
                      );
                    },
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Apartment ${apartmentModel.type}',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                          overflow: TextOverflow.ellipsis, // ✅ يمنع النص من التمدد
                        ),
                        const SizedBox(height: 8),
                        Text(
                          apartmentModel.city,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[900],
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "${apartmentModel.neighborhood} ",
                          style: TextStyle(color: Colors.grey[800], fontSize: 14),
                        ),
                        const SizedBox(height: 8),

                        Text(
                          'duration : day ${bookingModel.numberOfDays != null ? bookingModel.numberOfDays! : DateTime.parse(end).difference(DateTime.parse(start)).inDays}',
                          style: TextStyle(fontSize: 12, color: Colors.grey[800]),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),

                        Text(
                          "${apartmentModel.pricePerMonth} \$",
                          style: TextStyle(
                            color: Colors.green[800],
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
