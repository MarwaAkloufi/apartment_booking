class PendingBooking {
  final int id;
  final String tenantName;
  final String apartmentAddress;

  PendingBooking({
    required this.id,
    required this.tenantName,
    required this.apartmentAddress,
  });

  factory PendingBooking.fromJson(Map<String, dynamic> json) {
    return PendingBooking(
      id: json['id'],
      tenantName: '${json['user']['first_name']} ${json['user']['last_name']}',
      apartmentAddress: json['apartment']['address'],
    );
  }
}