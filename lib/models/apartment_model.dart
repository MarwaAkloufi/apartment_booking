
import 'dart:convert';
class ApartmentModel {
  final int id;
  final String city;
  final String? title;
  final double pricePerMonth;
  final String description;
  final String apartment_image;
  final String ownerName;
  final String ownerPhone;
  final String type;
  final int numberOfRooms;
  final double area;
  final List<String> details_image;
  final String neighborhood;
  final int bathrooms;
  final List<String> features;
  final String ownerId;
  final double? latitude;
  final double? longitude;
  final String address;
  ApartmentModel({
    required this.id,
    required this.city,
    required this.pricePerMonth,
    required this.description,
    required this.apartment_image,
    required this.area,
    required this.details_image,
    required this.ownerName,
    required this.ownerPhone,
    required this.numberOfRooms,
    required this.bathrooms,
    required this.neighborhood,
    required this.ownerId,
    required this.type,
    required this.features,
    required this.address,
    this.longitude,
    this.latitude,
    this.title
  });

  // فاكتوري للبيانات الأساسية (من allApartments)
  factory ApartmentModel.fromBasicJson(Map<String, dynamic> json) {
    return ApartmentModel(
      id: json['id'] ?? 0,
      type: json['type']?.toString() ?? 'عام',
      city: json['city']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      apartment_image: json['apartment_image']?.toString() ?? '',
      pricePerMonth: 0.0,
      description: '',
      area: 0.0,
      details_image: [],
      ownerName: '',
      ownerPhone: '',
      numberOfRooms: 0,
      bathrooms: 0,
      neighborhood: '',
      ownerId: '',
      features: [],
    );
  }

  // فاكتوري للتفاصيل الكاملة (من ApartmentDetails)
  factory ApartmentModel.fromDetailsJson(Map<String, dynamic> json) {
    // معالجة السعر
    double pricePerMonth = 0.0;
    if (json['price_per_month'] != null) {
      if (json['price_per_month'] is String) {
        pricePerMonth = double.tryParse(json['price_per_month']) ?? 0.0;
      } else if (json['price_per_month'] is num) {
        pricePerMonth = (json['price_per_month'] as num).toDouble();
      }
    }

    // معالجة الميزات
    List<String> featuresList = [];
    if (json['features'] != null) {
      if (json['features'] is String) {
        try {
          final decoded = jsonDecode(json['features']);
          if (decoded is List) {
            featuresList = List<String>.from(decoded);
          }
        } catch (e) {
          featuresList = json['features']
              .toString()
              .replaceAll('[', '')
              .replaceAll(']', '')
              .replaceAll('"', '')
              .split(',')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList();
        }
      } else if (json['features'] is List) {
        featuresList = List<String>.from(json['features']);
      }
    }

    // معالجة الصور التفصيلية
    List<String> detailsImages = [];
    if (json['details_image'] != null) {
      if (json['details_image'] is String) {
        try {
          final decoded = jsonDecode(json['details_image']);
          if (decoded is List) {
            detailsImages = List<String>.from(decoded);
          }
        } catch (e) {
          detailsImages = [json['details_image']];
        }
      } else if (json['details_image'] is List) {
        detailsImages = List<String>.from(json['details_image']);
      }
    }

    // اسم المالك
    String firstName = json['first name']?.toString() ?? '';
    String lastName = json['last name']?.toString() ?? '';
    String ownerName = '$firstName $lastName'.trim();

    return ApartmentModel(
      id: json['id'] ?? 0,
      type: json['type']?.toString() ?? 'عام',
      city: json['city']?.toString() ?? '',


      address: json['address']?.toString() ?? '',
      apartment_image: json['apartment_image']?.toString() ?? '',
      pricePerMonth: pricePerMonth,
      description: json['description']?.toString() ?? '',
      area: (json['area'] as num?)?.toDouble() ?? 0.0,
      details_image: detailsImages,
      ownerName: ownerName,
      ownerPhone: json['phoneOfOwner']?.toString() ?? '',
      numberOfRooms: (json['number_of_rooms'] as num?)?.toInt() ?? 0,
      bathrooms: (json['bathrooms'] as num?)?.toInt() ?? 0,
      neighborhood: json['neighborhood']?.toString() ?? '',
      ownerId: json['user_id']?.toString() ?? '0',
      features: featuresList,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longtude'] as num?)
          ?.toDouble(),
    );
  }

  // دالة لدمج البيانات الأساسية مع التفاصيل
  ApartmentModel mergeWithDetails(ApartmentModel details) {
    return ApartmentModel(
      id: this.id,
      type: this.type.isNotEmpty ? this.type : details.type,
      city: this.city.isNotEmpty ? this.city : details.city,
      address: this.address.isNotEmpty ? this.address : details.address,
      apartment_image: this.apartment_image.isNotEmpty
          ? this.apartment_image
          : details.apartment_image,
      pricePerMonth: details.pricePerMonth > 0 ? details.pricePerMonth : this
          .pricePerMonth,
      description: details.description.isNotEmpty ? details.description : this
          .description,
      area: details.area > 0 ? details.area : this.area,
      details_image: details.details_image.isNotEmpty
          ? details.details_image
          : this.details_image,
      ownerName: details.ownerName.isNotEmpty ? details.ownerName : this
          .ownerName,
      ownerPhone: details.ownerPhone.isNotEmpty ? details.ownerPhone : this
          .ownerPhone,
      numberOfRooms: details.numberOfRooms > 0 ? details.numberOfRooms : this
          .numberOfRooms,
      bathrooms: details.bathrooms > 0 ? details.bathrooms : this.bathrooms,
      neighborhood: details.neighborhood.isNotEmpty
          ? details.neighborhood
          : this.neighborhood,
      ownerId: details.ownerId.isNotEmpty ? details.ownerId : this.ownerId,
      features: details.features.isNotEmpty ? details.features : this.features,
      latitude: details.latitude ?? this.latitude,
      longitude: details.longitude ?? this.longitude,
    );
  }

  // دالة للتحقق إذا كانت الشقة تحتوي على تفاصيل كاملة
  bool hasFullDetails() {
    return pricePerMonth > 0 &&
        description.isNotEmpty &&
        numberOfRooms > 0;
  }

 //////////////////////////////////copy مشان الخريطة


  ApartmentModel copyWith({
    double? latitude,
    double? longitude,
  }) {
    return ApartmentModel(
      id: id,
      city: city,
      pricePerMonth: pricePerMonth,
      description: description,
      apartment_image: apartment_image,
      area: area,
      details_image: List.from(details_image),
      ownerName: ownerName,
      ownerPhone: ownerPhone,
      numberOfRooms: numberOfRooms,
      bathrooms: bathrooms,
      neighborhood: neighborhood,
      ownerId: ownerId,
      type: type,
      features: List.from(features),
      address: address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }








  /// 🟢 موديل افتراضي فارغ
  factory ApartmentModel.empty({String? title}) {
  return ApartmentModel(
  id: 0,
  title: title ?? "شقة غير معروفة",
  city: "",
  pricePerMonth: 0,
  description: "",
  apartment_image: "",
  area: 0,
  details_image: [],
  ownerName: "",
  ownerPhone: "",
  numberOfRooms: 0,
  bathrooms: 0,
  neighborhood: "",
  ownerId: "",
  type: "",
  features: [],
  address: "",
  );
  }
  }









