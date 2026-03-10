import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/add_apartment_model.dart';
import 'package:dio/dio.dart';

import '../services/apartment_sevice_owner.dart';
class AddApartmentScreen extends StatefulWidget {
  const AddApartmentScreen({super.key});

  @override
  State<AddApartmentScreen> createState() => _AddApartmentScreenState();
}

class _AddApartmentScreenState extends State<AddApartmentScreen> {
  late final ApartmentServiceOwner apartmentService;

  @override
  void initState() {
    super.initState();
    apartmentService = ApartmentServiceOwner();
  }

  final addressController = TextEditingController();
  final cityController = TextEditingController();
  final neighborhoodController = TextEditingController();
  final latitudeController = TextEditingController();
  final longitudeController = TextEditingController();
  final bathroomsController = TextEditingController();
  final typeController = TextEditingController();
  final roomsController = TextEditingController();
  final priceController = TextEditingController();
  final areaController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  final ImagePicker picker = ImagePicker();

  XFile? mainImage;
  List<XFile> detailsImages = [];
  bool? isAvailable;

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: const Color.fromARGB(255, 213, 242, 255),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(50),
        borderSide: BorderSide.none,
      ),
      errorStyle: TextStyle(color: Colors.red),
      contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    );
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  Future<void> pickMainImages() async {
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => mainImage = image);
    }
  }

  Future<void> pickDetailsImages() async {
    final images = await picker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() => detailsImages = images);
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Color(0xFFF5F9FF),
        appBar: AppBar(backgroundColor: Color(0xFFF5F9FF), elevation: 0),
        body: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Center(
              child: Text(
              'Add Apartment',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(height: 30),

            TextFormField(
              decoration: _inputDecoration('Address'),
              controller: addressController,
              validator: _requiredValidator,
            ),
            SizedBox(height: 12),

            TextFormField(
              decoration: _inputDecoration('City'),
              controller: cityController,
              validator: _requiredValidator,
            ),
            SizedBox(height: 12),

            TextFormField(
              decoration: _inputDecoration('Neighborhood'),
              controller: neighborhoodController,
              validator: _requiredValidator,
            ),
            SizedBox(height: 12),

            TextFormField(
              decoration: _inputDecoration('Latitude'),
              controller: latitudeController,
              keyboardType: TextInputType.number,
              validator: _requiredValidator,
            ),
            SizedBox(height: 12),

            TextFormField(
              decoration: _inputDecoration('Longitude'),
              controller: longitudeController,
              keyboardType: TextInputType.number,
              validator: _requiredValidator,
            ),
            SizedBox(height: 12),

            TextFormField(
              decoration: _inputDecoration('Bathrooms'),
              controller: bathroomsController,
              keyboardType: TextInputType.number,
              validator: _requiredValidator,
            ),
            SizedBox(height: 20),

            Text(
              'Is Available',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            RadioListTile<bool>(
              title: Text('Yes'),
              value: true,
              groupValue: isAvailable,
              onChanged: (v) => setState(() => isAvailable = v),
            ),
            RadioListTile<bool>(
              title: Text('No'),
              value: false,
              groupValue: isAvailable,
              onChanged: (v) => setState(() => isAvailable = v),
            ),

            if (isAvailable == null)
        Padding(
    padding: const EdgeInsets.only(left: 16),
    child: Text(
    'Please select availability',
    style: TextStyle(color: Colors.red),
    ),
    ),

    SizedBox(height: 12),

    TextFormField(
    decoration: _inputDecoration('Type'),
    controller: typeController,
    validator: _requiredValidator,
    ),
    SizedBox(height: 12),

    TextFormField(
    decoration: _inputDecoration('Number of rooms'),
    controller: roomsController,
    keyboardType: TextInputType.number,
    validator: _requiredValidator,
    ),
    SizedBox(height: 12),

    TextFormField(
    decoration: _inputDecoration('Price '),
    controller: priceController,
    keyboardType: TextInputType.number,
    validator: _requiredValidator,
    ),
    SizedBox(height: 12),

    TextFormField(
    decoration: _inputDecoration('Area'),
    controller: areaController,
    keyboardType: TextInputType.number,
    validator: _requiredValidator,
    ),
    SizedBox(height: 20),

    ElevatedButton.icon(
    onPressed: pickMainImages,
    icon: Icon(mainImage == null ? Icons.add_a_photo : Icons.check),
    label: Text(
    mainImage == null
    ? 'Upload main image'
        : 'Main image selected',
    style: TextStyle(color: Colors.blue),
    ),
    ),

    if (mainImage == null)
    Text(
    'Main image is required',
    style: TextStyle(color: Colors.red),
    ),
    SizedBox(height: 16),


                  ElevatedButton.icon(
                    onPressed: pickDetailsImages,
                    icon: Icon(Icons.photo_library, color: Colors.blue),
                    label: Text(
                      detailsImages.isEmpty
                          ? 'Upload details images'
                          : '${detailsImages.length} images selected',
                      style: TextStyle(color: Colors.blue),
                    ),
                  ),
                  if (detailsImages.isEmpty)
                    Text(
                      'details Images is required',
                      style: TextStyle(color: Colors.red),
                    ),
                  SizedBox(height: 30),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (_formKey.currentState!.validate() &&
                            isAvailable != null &&
                            mainImage != null) {
                          final request = AddApartmentModel(
                            address: addressController.text,
                            city: cityController.text,
                            neighborhood: neighborhoodController.text,
                            latitude: double.parse(latitudeController.text),
                            longitude: double.parse(longitudeController.text),
                            bathrooms: int.parse(bathroomsController.text),
                            type: typeController.text,
                            numberOfRooms: int.parse(roomsController.text),
                            pricePerMonth: double.parse(priceController.text),
                            area: int.parse(areaController.text),
                            isAvailable: isAvailable!,
                          );

                          try {
                            await apartmentService.addApartment(
                              data: request,
                              mainImage: File(mainImage!.path),
                              detailsImages: detailsImages
                                  .map((e) => File(e.path))
                                  .toList(),
                            );

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Apartment added successfully wait for admin approve',
                                ),
                              ),
                            );
                          } on DioException catch (e) {
                            print(e.response?.data);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Failed to add apartment')),
                            );
                          }
                        }
                      },
                      child: Text(
                        'Save Property',
                        style: TextStyle(color: Colors.blue),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ),
    );
  }
}




