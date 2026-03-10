import 'apartment_model.dart';

class BookingModel {
  final int? id;
  final ApartmentModel? apartment;

  // التواريخ والصيغة
  final String startDate; // ممكن تكون dd-MM-yyyy أو ISO حسب الرد
  final String endDate;

  // حالة وسعر ووقت
  final String status;
  final String? totalPrice;
  final String? createdAt;
  final String? updatedAt;

  // معرفات
  final int? userId;
  final int? apartmentId;

  // ملاحظات
  final String? notes;

  // حقول إضافية من رد الإنشاء (booking_summary)
  final String? renterName;
  final String? renterPhone;
  final String? ownerName;
  final String? ownerPhone;
  final String? apartmentTitle;
  final int? numberOfDays;

  BookingModel({
    this.id,
    this.apartment,
    required this.startDate,
    required this.endDate,
    required this.status,
    this.totalPrice,
    this.createdAt,
    this.updatedAt,
    this.userId,
    this.apartmentId,
    this.notes,
    this.renterName,
    this.renterPhone,
    this.ownerName,
    this.ownerPhone,
    this.apartmentTitle,
    this.numberOfDays,
  });

  // إنشاء: booking_summary (تواريخ بصيغة dd-MM-yyyy، وفيه أسماء وأرقام)
  factory BookingModel.fromCreateJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'] is String ? int.tryParse(json['id']) : json['id'] as int?,
      startDate: json['start_date']?.toString() ?? '',
      endDate: json['end_date']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      totalPrice: json['total_price']?.toString(),
      createdAt: json['created_at']?.toString(),
      renterName: json['renter_name']?.toString(),
      renterPhone: json['renter_phone']?.toString(),
      ownerName: json['owner_name']?.toString(),
      ownerPhone: json['owner_phone']?.toString(),
      apartmentTitle: json['apartment_title']?.toString(),
      numberOfDays: json['number_of_days'] is String
          ? int.tryParse(json['number_of_days'])
          : json['number_of_days'] as int?,
      apartmentId: null, // غير موجود في رد الإنشاء
    );
  }

  // تعديل: booking (تواريخ بصيغة ISO، ما فيه أسماء/أرقام)
  factory BookingModel.fromUpdateJson(Map<String, dynamic> json, {ApartmentModel? apartment}) {
    return BookingModel(
      id: json['id'] as int?,
      userId: json['user_id'] as int?,
      apartmentId: json['apartment_id'] as int?,
      startDate: json['start_date']?.toString() ?? '',
      endDate: json['end_date']?.toString() ?? '',
      totalPrice: json['total_price']?.toString(),
      status: json['status']?.toString() ?? 'pending',
      notes: json['notes']?.toString(),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      apartment: apartment,
      // حقول الملخص غير متوفرة في التعديل → تظل null
    );
  }

  // باراميترات الإرسال (Query) لعملية الإنشاء
  Map<String, dynamic> toCreateQueryParams() {
    return {
      'apartment_id': apartment?.id ?? apartmentId,
      'start_date': startDate, // dd-MM-yyyy
      'end_date': endDate,     // dd-MM-yyyy
    };
  }

  // باراميترات الإرسال (Query) لعملية التعديل
  Map<String, dynamic> toUpdateQueryParams(int bookingId) {
    return {
      'booking_id': bookingId,
      if (apartment?.id != null) 'apartment_id': apartment!.id,
      if (startDate.isNotEmpty) 'start_date': startDate,
      if (endDate.isNotEmpty) 'end_date': endDate,
    };
  }


  ////////////////////////////////////////

  factory BookingModel.fromAllJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'] as int?,
      userId: json['user_id'] as int?,
      apartmentId: json['apartment_id'] as int?,
      startDate: json['start_date']?.toString() ?? '',
      endDate: json['end_date']?.toString() ?? '',
      totalPrice: json['total_price']?.toString(),
      status: json['status']?.toString() ?? 'pending',
      notes: json['notes']?.toString(),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      apartment: json['apartment'] != null
          ? ApartmentModel.fromDetailsJson(json['apartment'])
          : null,
      // الحقول الإضافية (renterName, renterPhone, ownerName...) غير موجودة هنا → تظل null
    );
  }












}