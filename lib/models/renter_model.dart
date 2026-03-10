class RenterModel {
  final int bookingId;
  final String firstName;
  final String lastName;
  final String phone;

  RenterModel({
    required this.bookingId,
    required this.firstName,
    required this.lastName,
    required this.phone,
  });

  factory RenterModel.fromJson(Map<String, dynamic> json) {
    return RenterModel(
      bookingId: json['booking_id'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      phone: json['phone'],
    );
  }
}