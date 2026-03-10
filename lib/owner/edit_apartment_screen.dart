import 'dart:io';

import 'package:apartment_booking_application/constant.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/apartments_model.dart';
import '../services/apartment_sevice_owner.dart';

class EditApartmentScreen extends StatefulWidget {
  final Apartment apartment;

  const EditApartmentScreen({super.key, required this.apartment});

  @override
  State<EditApartmentScreen> createState() => _EditApartmentScreenState();
}

class _EditApartmentScreenState extends State<EditApartmentScreen> {
  final ApartmentServiceOwner service = ApartmentServiceOwner();

  late TextEditingController typeController;
  late TextEditingController cityController;
  late TextEditingController addressController;
  late TextEditingController priceController;
  late TextEditingController roomsController;

  File? newMainImage;
  List<File> newDetailsImages = [];

  String? oldMainImageUrl;
  List<String> oldDetailsImages = [];

  bool loading = false;

  @override
  void initState() {
    super.initState();

    typeController = TextEditingController(text: widget.apartment.type ?? '');
    cityController = TextEditingController(text: widget.apartment.city ?? '');
    addressController = TextEditingController(text: widget.apartment.address ?? '');
    priceController = TextEditingController(text: widget.apartment.pricePerMonth.toString() ?? '');
    roomsController = TextEditingController(text: widget.apartment.numberOfRooms.toString() ?? '');

    oldMainImageUrl = widget.apartment.apartmentImage;
    oldDetailsImages = widget.apartment.detailsImages;

    print('MAIN IMAGE: $oldMainImageUrl');
    print('DETAILS IMAGES: $oldDetailsImages');
  }

  @override
  void dispose() {
    typeController.dispose();
    cityController.dispose();
    addressController.dispose();
    priceController.dispose();
    roomsController.dispose();
    super.dispose();
  }

  Future<void> pickMainImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => newMainImage = File(picked.path));
    }
  }

  Future<void> pickDetailsImages() async {
    final picked = await ImagePicker().pickMultiImage();
    if (picked.isNotEmpty) {
      setState(() {
        newDetailsImages = picked.map((e) => File(e.path)).toList();
      });
    }
  }

  Widget networkImage(String url) {
    return Image.network(
      url.replaceAll('\\', '/'),
      fit: BoxFit.cover,
      errorBuilder:
          (context, error, stackTrace) => Container(
            color: Colors.grey.shade300,
            alignment: Alignment.center,
            child: const Icon(Icons.broken_image, size: 40, color: Colors.grey),
          ),
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const Center(child: CircularProgressIndicator(strokeWidth: 2));
      },
    );
  }

  Widget buildMainImage() {
    if (newMainImage != null) return Image.file(newMainImage!, fit: BoxFit.cover);

    if (oldMainImageUrl != null && oldMainImageUrl!.isNotEmpty) {
      return networkImage('$baseUrlSrorage$oldMainImageUrl');
    }

    return const Center(child: Icon(Icons.image, size: 80, color: Colors.grey));
  }

  Widget buildDetailsImages() {
    final widgets = <Widget>[
      if (newDetailsImages.isEmpty)
        ...oldDetailsImages.map((e) => networkImage('$baseUrlSrorage$e')),
      ...newDetailsImages.map((e) => Image.file(e, fit: BoxFit.cover)),
    ];

    if (widgets.isEmpty) {
      return const Text('No details images', style: TextStyle(color: Colors.grey));
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children:
          widgets
              .map(
                (img) => SizedBox(
                  width: 100,
                  height: 100,
                  child: ClipRRect(borderRadius: BorderRadius.circular(8), child: img),
                ),
              )
              .toList(),
    );
  }

  Future<void> submit() async {
    setState(() => loading = true);

    try {
      Map<String, dynamic> data = {'id': widget.apartment.id};

      if (typeController.text != widget.apartment.type) data['type'] = typeController.text;
      if (cityController.text != widget.apartment.city) data['city'] = cityController.text;
      if (addressController.text != widget.apartment.address)
        data['address'] = addressController.text;
      if (priceController.text != widget.apartment.pricePerMonth.toString()) {
        data['price_per_month'] = priceController.text;
      }
      if (roomsController.text != widget.apartment.numberOfRooms.toString()) {
        data['number_of_rooms'] = roomsController.text;
      }

      File? mainImg = newMainImage;
      List<File>? detailsImgs = newDetailsImages.isNotEmpty ? newDetailsImages : null;

      await service.updateApartment(
        apartmentId: widget.apartment.id,
        data: data,
        mainImage: mainImg,
        detailsImages: detailsImgs,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Update request sent. Waiting for admin approval.')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      print('Update error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Failed to send update request')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 255, 255, 255),
        title: const Text('Edit Apartment ', style: TextStyle(color: Color.fromARGB(255, 0, 0, 0))),
      ),
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),

      body:
          loading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                padding: const EdgeInsets.all(25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Main Image'),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: pickMainImage,
                      child: Container(
                        height: 180,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: buildMainImage(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text('Details Images'),
                    const SizedBox(height: 8),
                    buildDetailsImages(),
                    TextButton.icon(
                      onPressed: pickDetailsImages,
                      icon: const Icon(Icons.add, color: Colors.blue),
                      label: const Text('Add images', style: TextStyle(color: Colors.blue)),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: typeController,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color.fromARGB(255, 213, 242, 255),
                        labelText: 'type',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(40),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      ),
                    ),
                    SizedBox(height: 20),

                    TextField(
                      controller: cityController,
                      decoration: InputDecoration(
                        labelText: 'City',
                        filled: true,
                        fillColor: const Color.fromARGB(255, 213, 242, 255),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(40),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      ),
                    ),
                    SizedBox(height: 20),
                    TextField(
                      controller: addressController,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color.fromARGB(255, 213, 242, 255),
                        labelText: 'Address',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(40),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      ),
                    ),
                    SizedBox(height: 20),
                    TextField(
                      controller: priceController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color.fromARGB(255, 213, 242, 255),

                        labelText: 'Price per month',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(40),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      ),
                    ),
                    SizedBox(height: 20),
                    TextFormField(
                      controller: roomsController,
                      keyboardType: TextInputType.number,

                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color.fromARGB(255, 213, 242, 255),
                        labelText: 'Number of rooms',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(40),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      ),
                    ),
                    const SizedBox(height: 40),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: submit,
                        child: const Text('Save Changes', style: TextStyle(color: Colors.blue)),
                      ),
                    ),
                  ],
                ),
              ),
    );
  }
}
