class AddApartmentModel {
  final String address;
  final String city;
  final String neighborhood;
  final double latitude;
  final double longitude;
  final int bathrooms;
  final String type;
  final int numberOfRooms;
  final double pricePerMonth;
  final int area;
  final bool isAvailable;

  AddApartmentModel({
    required this.address,
    required this.city,
    required this.neighborhood,
    required this.latitude,
    required this.longitude,
    required this.bathrooms,
    required this.type,
    required this.numberOfRooms,
    required this.pricePerMonth,
    required this.area,
    required this.isAvailable,
  });

  Map<String, dynamic> toJson() {
    return {
      'address': address,
      'city': city,
      'neighborhood': neighborhood,
      'latitude': latitude,
      'longitude': longitude,
      'bathrooms': bathrooms,
      'type': type,
      'number_of_rooms': numberOfRooms,
      'price_per_month': pricePerMonth,
      'area': area,
      'is_available': isAvailable ? 1 : 0,
    };
  }
}