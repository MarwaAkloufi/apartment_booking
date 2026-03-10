import 'package:apartment_booking_application/constant.dart';
import 'package:apartment_booking_application/cubits/booking_process_cubit/booking_process_cubit.dart';
import 'package:apartment_booking_application/models/apartment_model.dart';
import 'package:apartment_booking_application/models/booking_model.dart';
import 'package:apartment_booking_application/pages/booking_summary_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/booking_process_cubit/booking_process_state.dart';

class BookingProcess extends StatelessWidget {
  static String id = 'BookingProcess';
  final ApartmentModel? apartmentModel;
  final BookingModel? bookingModel;

  BookingProcess({super.key, this.apartmentModel, this.bookingModel});

  final TextEditingController startDateController = TextEditingController();
  final TextEditingController endDateController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    if (bookingModel != null) {
      startDateController.text = bookingModel!.startDate.toString().split(' ')[0];
      endDateController.text = bookingModel!.endDate.toString().split(' ')[0];
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Booking Process',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue[100],
      ),
      body: BlocConsumer<BookingCubit, BookingProcessState>(
        listener: (context, state) {
          if (state is BookingProcessError) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
          }
          if (state is BookingProcessSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));

            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (context) => BookingSummaryPage(
                      booking: BookingModel(
                        id: state.bookingId,
                        apartment: state.apartment,
                        startDate: state.startDateBooking?.toString() ?? '',
                        endDate: state.endDateBooking?.toString() ?? '',
                        status: 'pending',
                        renterName: state.renterName,
                        renterPhone: state.renterPhone,
                        ownerName: state.ownerName,
                        ownerPhone: state.ownerPhone,
                        apartmentTitle: state.apartmentTitle,
                        numberOfDays: state.numberOfDays,
                        totalPrice: state.totalPrice,
                      ),
                    ),
              ),
            );
          }
          if (state is BookingProcessCancelled) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 230,
                    child: Image.network(
                      apartmentModel != null
                          ? '$baseUrlSrorage/apartment_images/${apartmentModel!.apartment_image}'
                          : bookingModel!.apartment!.apartment_image.startsWith('http')
                          ? bookingModel!.apartment!.apartment_image
                          : '$baseUrlSrorage/apartment_images/${bookingModel!.apartment!.apartment_image}',
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Text(
                        apartmentModel?.city ?? bookingModel!.apartment!.city,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 7),
                      Text(
                        apartmentModel?.neighborhood ?? bookingModel!.apartment!.neighborhood,
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.attach_money, color: Colors.green[800]),
                      Text(
                        '${apartmentModel?.pricePerMonth ?? bookingModel!.apartment!.pricePerMonth}',
                        style: TextStyle(
                          color: Colors.green[800],
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 14),

                  Text(
                    "Description",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      apartmentModel?.description ?? bookingModel!.apartment!.description,
                      style: TextStyle(fontSize: 16, color: Colors.grey[800], height: 1.5),
                    ),
                  ),
                  const SizedBox(height: 8),

                  const Divider(),
                  const SizedBox(height: 8),

                  Text(
                    'Enter booking information!',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo[600],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // التواريخ
                  TextFormField(
                    controller: startDateController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'Start date',
                      prefixIcon: Icon(Icons.calendar_today),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Start date required';
                      }
                      return null;
                    },
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null) {
                        startDateController.text = picked.toLocal().toString().split(' ')[0];
                        context.read<BookingCubit>().setStartDateBooking(picked);
                      }
                    },
                  ),

                  const SizedBox(height: 16),

                  TextFormField(
                    controller: endDateController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'End date',
                      prefixIcon: Icon(Icons.calendar_today),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'End date required';
                      }
                      return null;
                    },
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,

                        initialDate: DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null) {
                        endDateController.text = picked.toLocal().toString().split(' ')[0];
                        context.read<BookingCubit>().setEndDateBooking(picked);
                      }
                    },
                  ),

                  const SizedBox(height: 20),

                  // زر التأكيد
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          DateTime start = DateTime.parse(startDateController.text);
                          DateTime end = DateTime.parse(endDateController.text);

                          if (end.isBefore(start)) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("تاريخ النهاية يجب أن يكون بعد البداية"),
                              ),
                            );
                            return;
                          }

                          if (bookingModel != null) {
                            // تعديل حجز
                            context.read<BookingCubit>().updateBooking(
                              bookingId: bookingModel!.id!,
                              apartment: bookingModel!.apartment,
                              newStart: start,
                              newEnd: end,
                            );
                          } else {
                            // حجز جديد
                            context.read<BookingCubit>().bookApartment(apartmentModel!);
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text(
                        'Booking confirmation',
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
