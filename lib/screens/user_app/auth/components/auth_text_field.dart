// screens/user_app/auth/components/auth_text_field.dart

import 'package:flutter/material.dart';
import '../../../../utils/constants.dart'; // Adjust path as needed

class AuthTextField extends StatelessWidget {
  final TextEditingController controller;
  final String labelText;
  final IconData icon;
  final bool isPassword;
  final TextInputType keyboardType;

  // Removed the explicit textColor parameter to simplify usage.
  // Text and label color is explicitly set to black for contrast against white/light background.
  const AuthTextField({
    super.key,
    required this.controller,
    required this.labelText,
    required this.icon,
    this.isPassword = false,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    const Color inputTextColor = Colors.black;

    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: isPassword,
      style: const TextStyle(color: inputTextColor), 
      decoration: InputDecoration(
        labelText: labelText,
        labelStyle: const TextStyle(color: inputTextColor),
        floatingLabelStyle: const TextStyle(color: kAccentColor),
        prefixIcon: Icon(icon, color: kPrimaryColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kBorderRadius),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kBorderRadius),
          borderSide: BorderSide(color: kPrimaryColor.withOpacity(0.5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kBorderRadius),
          borderSide: const BorderSide(color: kAccentColor, width: 2.0),
        ),
        fillColor: kCardColor, 
        filled: true,
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your $labelText.';
        }
        return null;
      },
    );
  }
}
