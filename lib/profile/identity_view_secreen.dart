import 'dart:io';
import 'package:flutter/material.dart';

class IdentityViewScreen extends StatelessWidget {
  final File? idImage;

  const IdentityViewScreen({super.key, required this.idImage});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Documents"),
        backgroundColor: Colors.black,
      ),
      body: Center(
        child: idImage == null
            ? const Text(
          "No identity image",
          style: TextStyle(color: Colors.white),
        )
            : Image.file(idImage!),
      ),
    );
  }
}