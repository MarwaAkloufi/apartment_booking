

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/tabs_booking_cubit/tabs_booking_cubit.dart';
import '../cubits/tabs_booking_cubit/tabs_booking_state.dart';
import '../models/booking_model.dart';
import '../services/tabs_booking_service.dart';
import '../widgets/custom_card_booking.dart';

class MyReservations extends StatelessWidget {
  static String id = 'MyReservations';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = TabsBookingCubit(TabsBookingService());
        cubit.fetchBookings();
        return cubit;
      },
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: const Text(
              "My Reservations",
              style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
            ),
            backgroundColor: Colors.blue[100],
            bottom: const TabBar(
              labelColor: Colors.indigo,
              unselectedLabelColor: Colors.grey,
              tabs: [
                Tab(text: "Current"),
                Tab(text: "Past"),
                Tab(text: "Cancelled"),
              ],
            ),
          ),
          body: SafeArea(
            child: BlocBuilder<TabsBookingCubit, TabsBookingState>(
              builder: (context, state) {
                if (state is TabsBookingInitial) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is TabsBookingError) {
                  return Center(child: Text(state.message));
                } else if (state is TabsBookingLoaded || state is TabsBookingChanged) {
                  final bookings = state.bookings;

                  final currentBookings =
                  bookings.where((b) => b.status == "pending").toList();
                  final pastBookings =
                  bookings.where((b) => b.status == "approved").toList();
                  final cancelledBookings =
                  bookings.where((b) => b.status == "canceled").toList();

                  return Column(
                    children: [
                      Expanded(
                        child: TabBarView(
                          children: [
                            buildBookingsList(currentBookings),
                            buildBookingsList(pastBookings),
                            buildBookingsList(cancelledBookings),
                          ],
                        ),
                      )
                    ],
                  );
                } else {
                  return const Center(child: Text("لا يوجد بيانات"));
                }
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget buildBookingsList(List<BookingModel> bookings) {
    if (bookings.isEmpty) {
      return const Center(child: Text("No Reservations"));
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final booking = bookings[index];
        return CustomCardBooking(
          apartmentModel: booking.apartment!,
          bookingModel: booking,
        );
      },
    );
  }
}