import 'package:flutter/material.dart';
class CustomTextFiled extends StatelessWidget {
  CustomTextFiled({required this.hint,required this.Maxlin,this.controller,
    this.keyboardType=TextInputType.text,this.onSubmitted});
final String hint;
final  int Maxlin;
  final TextEditingController? controller;
  final TextInputType keyboardType;
 final Function(String)? onSubmitted;
  Widget build(BuildContext context) {
    return TextField(
     // maxLength:
      maxLines: Maxlin,
      controller: controller,
      keyboardType: keyboardType,
      onSubmitted: onSubmitted,
      cursorColor: Colors.grey,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey),
        border: buildBorder(),
        enabledBorder: buildBorder(),
        focusedBorder: buildBorder(Colors.blue[200]),
      ),
    );
  }

  OutlineInputBorder buildBorder([color]) {
    return OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: color ?? Colors.grey,
        )
    );
  }

}
