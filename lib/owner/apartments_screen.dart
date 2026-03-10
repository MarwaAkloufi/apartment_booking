import 'package:flutter/material.dart';

import '../models/apartments_model.dart';
import '../services/apartment_sevice_owner.dart';
import 'owner_apartment_card.dart';
class ApartmentsScreen extends StatefulWidget {
  const ApartmentsScreen({super.key});

  @override
  State<ApartmentsScreen> createState() => _ApartmentsScreenState();
}

class _ApartmentsScreenState extends State<ApartmentsScreen> {
  late Future<List<Apartment>> _futureApartments;
  ApartmentServiceOwner service = ApartmentServiceOwner();
  List<Apartment> apartments = [];
  @override
  void initState() {
    super.initState();
    _futureApartments = ApartmentServiceOwner().getOwnerApartments();
  }

  void _reload() {
    setState(() {
      _futureApartments = ApartmentServiceOwner().getOwnerApartments();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 255, 255, 255),
        title: Text(
          'My Apartments',
          style: TextStyle(color: const Color.fromARGB(255, 0, 0, 0)),
        ),
      ),
      body: FutureBuilder<List<Apartment>>(
        future: _futureApartments,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("error: ${snapshot.error}"));
          }

          final apartments = snapshot.data ?? [];
          print(apartments);
          print(apartments.runtimeType);

          if (apartments.isEmpty) {
            return const Center(child: Text("no apartments"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: apartments.length,
            itemBuilder: (context, index) {
              final apartment = apartments[index];
              print(apartment.id);
              return OwnerApartmentCard(
                apartment: apartment,
                onDelete: () async {
                  try {
                    await service.deleteApartment(apartment.id);

                    setState(() {
                      apartments.removeWhere((a) => a.id == apartment.id);
                    });

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Apartment deleted successfully'),
                      ),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Failed to delete apartment'),
                      ),
                    );
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}