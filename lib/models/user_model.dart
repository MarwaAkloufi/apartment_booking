import 'dart:io';

class UserModel {
  String? firstName;
  String? lastName;
  String? birthDate;
  File? profileImage;
  File? idImage;
  String? role;
  String? profileImageUrl;
  String? idImageUrl;

  UserModel({
    this.firstName,
    this.lastName,
    this.birthDate,
    this.profileImage,
    this.idImage,
    this.profileImageUrl,
    this.idImageUrl,
  });
  factory UserModel.fromMap(Map<String, dynamic> json) => UserModel(
    firstName: json["first_name"],
    lastName: json["last_name"],
    birthDate: json["birth_date"],
    profileImageUrl: json["profile_image"],
    idImageUrl: json["id_image"],

  );

  Map<String, dynamic> toMap() => {
    "first_name": firstName,
    "last_name": lastName,
    "birth_date": birthDate,

  };
}