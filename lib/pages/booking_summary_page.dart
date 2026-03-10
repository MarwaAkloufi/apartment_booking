import 'package:apartment_booking_application/constant.dart';
import 'package:apartment_booking_application/pages/rating_screen.dart';
import 'package:apartment_booking_application/pages/result_search_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/booking_process_cubit/booking_process_cubit.dart';
import '../cubits/booking_process_cubit/booking_process_state.dart';
import '../models/booking_model.dart';
import '../widgets/card_container.dart';
import 'Inbox_screen.dart';
import 'booking_process.dart';
import 'explore_page.dart';
import 'home_page.dart';
import 'my_reservations.dart';
import 'notification_screen.dart';

class BookingSummaryPage extends StatelessWidget {
  final BookingModel booking;

  const BookingSummaryPage({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final start = booking.startDate;
    final end = booking.endDate;

    int priceDay = (booking.apartment!.pricePerMonth / 30).round();

    int duration =
        booking.numberOfDays != null
            ? booking.numberOfDays!
            : DateTime.parse(end).difference(DateTime.parse(start)).inDays;

    int totalPrice = duration * priceDay;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'Booking Summary',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue[100],
      ),
      body: BlocConsumer<BookingCubit, BookingProcessState>(
        listener: (context, state) {
          if (state is BookingProcessCancelled) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
            Navigator.pop(context); // بعد الإلغاء نرجع للخلف
          }
          if (state is BookingProcessError) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم الالغاء')));
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                // صورة الشقة
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    booking.apartment!.apartment_image.startsWith('http')
                        ? booking.apartment!.apartment_image
                        : '$baseUrlSrorage/apartment_images/${booking.apartment!.apartment_image}',
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 16),

                // تفاصيل الحجز
                buildCard("📅 Details Booking", [
                  infoRow('Start date:', booking.startDate.toString().split(' ')[0]),
                  infoRow('End date:', booking.endDate.toString().split(' ')[0]),
                  infoRow('Status:', booking.status),
                ]),
                const SizedBox(height: 12),
                // بيانات المستأجر
                buildCard("📅 Details Booking", [
                  infoRow('City:', booking.apartment!.city),
                  infoRow('neighborhood:', booking.apartment!.neighborhood),
                ]),

                const SizedBox(height: 12),

                // تفاصيل الدفع
                buildCard("💰 Payment Details", [
                  infoRow('Daily Price:', '\$$priceDay'),
                  infoRow('Number of days:', '$duration'),
                  infoRow('Total Price:', '\$$totalPrice'),
                ]),

                const SizedBox(height: 20),

                // زر الدفع
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(const SnackBar(content: Text("✅ اضغط للدفع لإكمال العملية")));
                    },
                    icon: const Icon(Icons.payment),
                    label: const Text(
                      'Payment completion!',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[700],
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      textStyle: const TextStyle(fontSize: 18),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // زر تعديل الحجز
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                      onPressed: () {
                        if (booking.status.toLowerCase() != "approved") {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("لا يمكنك تعديل الحجز قبل موافقة المالك"),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }

                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => BookingProcess(bookingModel: booking)),
                        );


                      /*
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => BookingProcess(bookingModel: booking)),
                      );*/
                    },
                    icon: const Icon(Icons.edit),
                    label: const Text(
                      'Reservation modification',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      textStyle: const TextStyle(fontSize: 18),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      context.read<BookingCubit>().cancelBooking(booking.id!);
                    },
                    icon: const Icon(Icons.cancel),
                    label: const Text(
                      'Cancel Booking',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      textStyle: const TextStyle(fontSize: 18),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => RatingScreen(
                                bookingId: booking.id!,
                                apartmentId: booking.apartment!.id,
                              ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.rate_review),
                    label: const Text(
                      'Please rate your apartment!',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade700,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      textStyle: const TextStyle(fontSize: 18),
                    ),
                  ),
                ),

                //////////////////////////////////////
                SizedBox(height: 24),
                ScrollbarTheme(
                  data: ScrollbarThemeData(
                    thickness: WidgetStateProperty.all(3),
                    thumbColor: WidgetStateProperty.all(Colors.blue),
                    trackColor: WidgetStateProperty.all(Colors.blue[100]),
                  ),
                  child: Scrollbar(
                    // thumbVisibility: true,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          CardContainer(icon: Icons.home, label: 'Home', routeName: HomePage.id),
                          SizedBox(width: 16),
                          CardContainer(
                            icon: Icons.explore,
                            label: 'Explore',
                            routeName: ExplorePage.id,
                          ),
                          SizedBox(width: 16),
                          CardContainer(
                            icon: Icons.person,
                            label: 'Profile',
                            routeName: ResultSearchPage.id,
                          ),
                          SizedBox(width: 16),

                          CardContainer(
                            icon: Icons.notification_add,
                            label: 'notification',
                            routeName: '',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => NotificationsScreen(userId: "555"),
                                ),
                              );
                            },
                          ),

                          SizedBox(width: 16),
                          CardContainer(
                            icon: Icons.favorite_border,
                            label: 'Saved',
                            routeName: InboxScreen.id,
                          ),

                          SizedBox(width: 16),
                          CardContainer(
                            icon: Icons.person,
                            label: 'Profile',
                            routeName: ResultSearchPage.id,
                          ),
                          SizedBox(width: 16),
                          CardContainer(
                            icon: Icons.table_chart,
                            label: 'MyBookings',
                            routeName: MyReservations.id,
                            isSelected: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget buildCard(String title, List<Widget> children) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.indigo,
              ),
            ),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
          Text(value, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}
