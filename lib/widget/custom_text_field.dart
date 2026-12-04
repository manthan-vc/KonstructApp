import 'package:flutter/material.dart';

import 'custom_text_t.dart';

class CustomTextField extends StatelessWidget {
  const CustomTextField({
    super.key,
    this.hintText,
    this.controller,
    this.label,
    this.enableBorder,
    this.focusedBorder,
    this.isObscured = false,
    this.onChanged,
    this.prefix,
    this.suffixIcon, // Added this parameter
  });

  final String? hintText;
  final TextEditingController? controller;
  final String? label;
  final InputBorder? enableBorder;
  final InputBorder? focusedBorder;
  final bool? isObscured;
  final Function(String)? onChanged;
  final Widget? prefix;
  final Widget? suffixIcon; // Added this parameter

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 7.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: TText(label!),
            ),

          TextFormField(
            controller: controller,
            obscureText: isObscured ?? false,
            onChanged: onChanged,
            decoration: InputDecoration(
              prefix: prefix,
              suffixIcon: suffixIcon, // Added this line
              hintText: hintText,
              enabledBorder: enableBorder ??
                  OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0)
                  ),
              focusedBorder: focusedBorder ??
                  OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0)
                  ),
            ),
          )
        ],
      ),
    );
  }
}
