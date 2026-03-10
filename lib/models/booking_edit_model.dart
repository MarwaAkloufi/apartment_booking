import 'package:apartment_booking_application/models/renter_model.dart';

class BookingEdaitModel {
  final int id;
  final String apartmentAddress;
  final DateTime startDate;
  final DateTime endDate;
  final String status;


  final String renterName;
  final String renterPhone;

  BookingEdaitModel({
    required this.id,
    required this.apartmentAddress,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.renterName,
    required this.renterPhone,
  });

  factory BookingEdaitModel.fromJson(
      Map<String, dynamic> json,
      RenterModel renter,
      ) {
    return BookingEdaitModel(
      id: json['id'],
      status: json['status'],
      apartmentAddress: json['apartment']['address'],
      startDate: DateTime.parse(json['start_date']),
      endDate: DateTime.parse(json['end_date']),
      renterName: '${renter.firstName} ${renter.lastName}',
      renterPhone: renter.phone,
    );
  }
}