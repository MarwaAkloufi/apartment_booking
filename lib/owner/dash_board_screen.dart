import 'package:flutter/material.dart';

import '../models/dashboard_model.dart';
import '../services/dash_bord_services.dart';
import 'add_apartment_screen.dart';
import 'apartments_screen.dart';
import 'booking_screen.dart';
import 'owner_bookings_screen.dart';
class DashBordScreen extends StatefulWidget {
  static String id='DashBordScreen';
  const DashBordScreen({super.key});

  @override
  State<DashBordScreen> createState() => _DashBordScreenState();
}

class _DashBordScreenState extends State<DashBordScreen> {
  final DashboardService _service = DashboardService();

  DashboardModel? dashboard;
  bool loading = true;

  @override
  void initState() {
    super.initState();

    fetchDashboard();
  }

  Future<void> fetchDashboard() async {
    try {
      int owner = 0, booked = 0, pending = 0, available = 0;

      try {
        owner = await _service.ownerApartmentsCount();
      } catch (_) {}
      try {
        booked = await _service.bookedApartmentsCount();
      } catch (_) {}
      try {
        pending = await _service.pendingApartmentsCount();
      } catch (_) {}

      setState(() {
        dashboard = DashboardModel(
          apartments: owner,
          booked: booked,
          pending: pending,
          available: available,
        );
        loading = false;
      });
    } catch (_) {
      loading = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: const Color(0xFF6EADD1),
          centerTitle: true,
          title: const Text('Dashboard', style: TextStyle(color: Colors.white)),
        ),
        body: loading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
            onRefresh: fetchDashboard,
            child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.2,
                ),
                  children: [
                    statCard(
                      Icons.home,
                      dashboard!.apartments,
                      'Apartments',
                      Colors.blue,
                    ),
                    statCard(
                      Icons.check_circle,
                      dashboard!.booked,
                      'Booked',
                      Colors.green,
                    ),
                    statCard(
                      Icons.pending,
                      dashboard!.pending,
                      'Pending',
                      Colors.orange,
                    ),
                    // statCard(
                    //   Icons.meeting_room,
                    //   dashboard!.available,
                    //   'Available',
                    //   Colors.teal,
                    // ),
                  ],
                ),

                  const SizedBox(height: 20),

                  dashboardButton(
                    icon: Icons.add_home,
                    text: 'Add Apartment',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddApartmentScreen(),
                      ),
                    ),
                  ),

                  dashboardButton(
                    icon: Icons.apartment,
                    text: 'My Apartments',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ApartmentsScreen(),
                      ),
                    ),
                  ),

                  dashboardButton(
                    icon: Icons.book_online,
                    text: 'Booked Apartments',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const OwnerBookingsScreen(),
                      ),
                    ),
                  ),

                  dashboardButton(
                    icon: Icons.pending,
                    text: 'Pending Requests',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const BookingScreen()),
                    ),
                  ),
                ],
            ),
        ),
    );
  }
}





Widget statCard(IconData icon, int value, String title, Color color) {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [
        BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
      ],
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        const SizedBox(height: 8),
        Text(
          value.toString(),
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        Text(title, style: const TextStyle(color: Colors.grey)),
      ],
    ),
  );
}

Widget dashboardButton({
  required IconData icon,
  required String text,
  required VoidCallback onTap,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFEFF6FF),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: onTap,
        icon: Icon(icon, color: Colors.blue),
        label: Text(
          text,
          style: const TextStyle(
            color: Colors.blue,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ),
  );
}