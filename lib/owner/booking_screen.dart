import 'package:flutter/material.dart';

import 'booking_edit_list.dart';
import 'new_booking_list.dart';
class BookingScreen extends StatelessWidget {
  const BookingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: Text(
              'booking request',
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: const Color.fromARGB(255, 110, 173, 225),

            bottom: TabBar(
              isScrollable: false,
              indicatorColor: Colors.white,
              tabs: [
                Tab(text: 'new'),
                Tab(text: 'edit'),
              ],
            ),
          ),
          body: const TabBarView(
            children: [NewBookingList(), BookingEdaitList()],
          ),
        ),
      ),
    );
  }
}