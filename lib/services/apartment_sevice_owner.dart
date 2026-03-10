import 'dart:io';
import 'package:apartment_booking_application/constant.dart';
import 'package:apartment_booking_application/services/user_service2.dart';
import '../models/add_apartment_model.dart';
import 'package:dio/dio.dart';
import '../models/apartments_model.dart';
class ApartmentServiceOwner {


  final Dio _dio = Dio(BaseOptions(baseUrl:'$baseUrl'));

  Future<void> addApartment({
    required AddApartmentModel data,
    required File mainImage,
    required List<File> detailsImages,
  }) async {
    final user=await UserService2.getCurrentUser();
    final acessToken=user["token"];

    if (user == null) throw Exception('Token not found');

    final formData = FormData.fromMap({
      ...data.toJson(),
      'apartment_image': await MultipartFile.fromFile(mainImage.path),
      'details_image[]': [
        for (var img in detailsImages) await MultipartFile.fromFile(img.path),
      ],
    });

    await _dio.post(
      '/apartments',
      data: formData,
      options: Options(
        headers: {
          'Authorization': 'Bearer $acessToken',
          'Accept': 'application/json',
        },
      ),
    );
  }

  Future<List<Apartment>> getOwnerApartments() async {
    final user=await UserService2.getCurrentUser();
    final acessToken=user["token"];
    final response = await _dio.get(
      '/OwnerApartments',
      options: Options(
        headers: {
          'Authorization': 'Bearer $acessToken',
          'Accept': 'application/json',
        },
      ),
    );

    final data = response.data;

    if (data is List) {
      return data.map((e) => Apartment.fromJson(e)).toList();
    }

    if (data is Map) {
      print('Unexpected Map response: $data');
      return [];
    }

    print('Unexpected response type: ${data.runtimeType}');
    return [];
  }

  Future<void> deleteApartment(int apartment_id) async {
    final user=await UserService2.getCurrentUser();
    final acessToken=user["token"];
    if (user == null) throw Exception('Token not found');

    await _dio.delete(
      '/apartments',
      data: {'apartment_id': apartment_id},
      options: Options(
        headers: {
          'Authorization': 'Bearer $acessToken',
          'Accept': 'application/json',
        },
      ),
    );
  }

  Future<void> updateApartment({
    required int apartmentId,
    required Map<String, dynamic> data,
    File? mainImage,
    List<File>? detailsImages,
  }) async {
    final user=await UserService2.getCurrentUser();
    final acessToken=user["token"];
    final formData = FormData.fromMap({
      'id': apartmentId,
      ...data,

      if (mainImage != null)
        'apartment_image': await MultipartFile.fromFile(mainImage.path),

      if (detailsImages != null && detailsImages.isNotEmpty)
        'details_image[]': [
          for (var img in detailsImages) await MultipartFile.fromFile(img.path),
        ],
    });

    await _dio.post(
      '/apartmentsUpdate',
      data: formData,
      options: Options(
        headers: {
          'Authorization': 'Bearer $acessToken',
          'Accept': 'application/json',
        },
      ),
    );
  }
}