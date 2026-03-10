
  class OwnerBookingModel {
  final int id;
  final String startDate;
  final String endDate;
  final String totalPrice;
  final String status;

  final String apartmentAddress;
  final String apartmentCity;

  final String userName;
  final String userPhone;

  OwnerBookingModel({
  required this.id,
  required this.startDate,
  required this.endDate,
  required this.totalPrice,
  required this.status,
  required this.apartmentAddress,
  required this.apartmentCity,
  required this.userName,
  required this.userPhone,
  });

  factory OwnerBookingModel.fromJson(Map<String, dynamic> json) {
  return OwnerBookingModel(
  id: json['id'],
  startDate: json['start_date'],
  endDate: json['end_date'],
  totalPrice: json['total_price'],
  status: json['status'],
  apartmentAddress: json['apartment']['address'],
  apartmentCity: json['apartment']['city'],
  userName: '${json['user']['first_name']} ${json['user']['last_name']}',
  userPhone: json['user']['phone'],
  );
  }
  }



















