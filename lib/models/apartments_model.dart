class Apartment {
  final int id;
  final String type;
  final String address;
  final String city;
  final double pricePerMonth;
  final int numberOfRooms;
  final bool isAvailable;
  final String? apartmentImage;
  final List<String> detailsImages;

  Apartment({
    required this.id,
    required this.type,
    required this.address,
    required this.city,
    required this.pricePerMonth,
    required this.numberOfRooms,
    required this.isAvailable,
    this.apartmentImage,
    this.detailsImages = const [],
  });

  factory Apartment.fromJson(Map<String, dynamic> json) {
    final rawDetails = json['details_image'];

    List<String> parsedDetails = [];

    if (rawDetails is List) {
      parsedDetails = rawDetails.map((e) => e.toString()).toList();
    } else if (rawDetails is String) {

      if (rawDetails.trim().startsWith('[')) {

        parsedDetails = rawDetails
            .replaceAll('[', '')
            .replaceAll(']', '')
            .replaceAll('"', '')
            .split(',')
            .where((e) => e.trim().isNotEmpty)
            .toList();
      } else if (rawDetails.isNotEmpty) {
        parsedDetails = [rawDetails];
      }
    }

    return Apartment(
      id: json['id'],
      type: json['type'] ?? '',
      address: json['address'] ?? '',
      city: json['city'] ?? '',
      pricePerMonth: double.tryParse(json['price_per_month'].toString()) ?? 0.0,
      numberOfRooms: int.tryParse(json['number_of_rooms'].toString()) ?? 0,
      isAvailable: json['is_available'] == 1 || json['is_available'] == true,
      apartmentImage: json['apartment_image'],
      detailsImages: parsedDetails,
    );
  }
}