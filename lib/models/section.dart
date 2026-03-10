
import 'package:apartment_booking_application/models/apartment_model.dart';

class Section {
  final String title;
  final List<ApartmentModel> apartments;

  Section({
    required this.title,
    required this.apartments,
  });

  factory Section.fromJson(Map<String, dynamic> json) {
    List<ApartmentModel> apartments = (json['apartments'] as List? ?? [])
        .map((aptJson) => ApartmentModel.fromBasicJson(aptJson))
        .toList();
    return Section(
      title: json['address'] ?? '',
      apartments: apartments,
    );
  }
}






