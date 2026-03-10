
import 'package:flutter/material.dart';
import '../models/apartments_model.dart';
import 'edit_apartment_screen.dart';

class OwnerApartmentCard extends StatelessWidget {
final Apartment apartment;
final VoidCallback onDelete;

const OwnerApartmentCard({
super.key,
required this.apartment,
required this.onDelete,
});

@override
Widget build(BuildContext context) {
return Card(
margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
color: const Color.fromARGB(255, 234, 248, 255),
elevation: 3,
child: Padding(
padding: const EdgeInsets.all(12),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
apartment.type,
style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
),

const SizedBox(height: 6),

Row(
children: [
const Icon(Icons.location_on, size: 16, color: Colors.grey),
const SizedBox(width: 4),
Expanded(
child: Text(
"${apartment.city} - ${apartment.address}",
overflow: TextOverflow.ellipsis,
),
),
],
),

const SizedBox(height: 6),

Row(
children: [
const Icon(Icons.attach_money, size: 16, color: Colors.grey),
const SizedBox(width: 4),
Text("${apartment.pricePerMonth} / month"),
],
),

const SizedBox(height: 6),

Row(
children: [
const Icon(Icons.bed, size: 16, color: Colors.grey),
const SizedBox(width: 4),
Text("${apartment.numberOfRooms} rooms"),
],
),

const SizedBox(height: 8),

const Divider(height: 20),

Row(
children: [
IconButton(
icon: Icon(Icons.edit),
onPressed: () {
Navigator.push(
context,
MaterialPageRoute(
builder: (_) =>
EditApartmentScreen(apartment: apartment),
),
);
},
),
Align(
alignment: Alignment.centerRight,
child: IconButton(
icon: const Icon(Icons.delete, color: Colors.red),
onPressed: onDelete,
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