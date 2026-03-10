import 'dart:io';
import 'package:apartment_booking_application/profile/wait_screen.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';

import '../core/app_user.dart';
import '../models/user_model.dart';
import '../services/user_services.dart';
import 'file_load.dart';

class UserDaitalis extends StatefulWidget {
  final String tempToken;
  final String role;

  const UserDaitalis({super.key, required this.tempToken, required this.role});

  @override
  State<UserDaitalis> createState() => _UserDaitalisState();
}

class _UserDaitalisState extends State<UserDaitalis> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();

  File? _profileImage;
  File? _idImage;
  final ImagePicker _picker = ImagePicker();
  DateTime date = DateTime(2000, 1, 1);

  Future<void> pickProfileImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _profileImage = File(picked.path);
      });
    }
  }

  Future<void> saveUser() async {
    if (!_formKey.currentState!.validate()) return;

    if (_profileImage == null || _idImage == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء رفع جميع الصور المطلوبة')),
      );
      return;
    }

    final newUser = UserModel(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      birthDate:
      "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}",
      profileImage: _profileImage,
      idImage: _idImage,
    );
    AppUser.currentUser = newUser;
    final success = await UserServices.createOne(
      newuser: newUser,
      tempToken: widget.tempToken,
      role: widget.role,
    );

    if (!mounted) return;

    if (success) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => WaitingScreen()),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('فشل حفظ البيانات')));
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                  children: [
                  const SizedBox(height: 80),
              const Text(
                'Personal Information',
                style: TextStyle(
                  color: Color(0xff007BFF),
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 40),
              GestureDetector(
                onTap: pickProfileImage,
                child: CircleAvatar(
                  radius: 55,
                  backgroundColor: Colors.blue,
                  child: CircleAvatar(
                    radius: 50,
                    backgroundImage: _profileImage != null
                        ? FileImage(_profileImage!)
                        : null,
                    child: _profileImage == null
                        ? const Icon(Icons.camera_alt, size: 35)
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Text('Upload Profile Image'),
              const SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 150,
                    child: TextFormField(
                      controller: _firstNameController,
                      validator: (v) => v == null || v.isEmpty ? 'مطلوب' : null,
                      decoration: _inputDecoration('First Name'),
                    ),
                  ),
                  const SizedBox(width: 20),
                  SizedBox(
                    width: 150,
                    child: TextFormField(
                      controller: _lastNameController,
                      validator: (v) => v == null || v.isEmpty ? 'مطلوب' : null,
                      decoration: _inputDecoration('Last Name'),
                    ),
                  ),
                ],
              ),

                    const SizedBox(height: 20),
                    Text(
                      '${date.year}/${date.month}/${date.day}',
                      style: const TextStyle(fontSize: 18),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        DateTime? newDate = await showDatePicker(
                          context: context,
                          initialDate: date,
                          firstDate: DateTime(1900),
                          lastDate: DateTime.now(),
                        );
                        if (newDate != null) {
                          setState(() => date = newDate);
                        }
                      },
                      child: const Text('Select Birth Date'),
                    ),
                    const SizedBox(height: 20),
                    UploadIDCard(
                      onImageSelected: (file) {
                        setState(() {
                          _idImage = file;
                        });
                      },
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: saveUser,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 12,
                        ),
                      ),
                      child: const Text(
                        'Save',
                        style: TextStyle(color: Colors.white, fontSize: 18),
                      ),
                    ),
                  ],
              ),
            ),
        ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xff007BFF)),
      ),
    );
  }
}