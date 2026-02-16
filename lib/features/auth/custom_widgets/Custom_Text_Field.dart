import 'package:flutter/material.dart';
import '../../../core/constants/color_managers.dart';
import '../../../core/constants/text_styles.dart';

class CustomTextField extends StatefulWidget {
  final String labelName;
  final bool isPassword;
  final TextEditingController? controller;

  const CustomTextField({
    super.key,
    required this.labelName,
    this.isPassword = false,
    this.controller,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    final label = widget.labelName.toLowerCase();
    Icon? prefixIcon;

    // ترتيب الشروط بحيث "كنيسة" تسبق "اسم"
    if (label.contains('church') || label.contains('كنيسة')) {
      prefixIcon = const Icon(Icons.church, color: ColorManagers.kBlue);
    } else if (label.contains('email') || label.contains('بريد')) {
      prefixIcon = const Icon(Icons.email, color: ColorManagers.kBlue);
    } else if (widget.isPassword || label.contains('كلمة السر')) {
      prefixIcon = const Icon(Icons.lock, color: ColorManagers.kBlue);
    } else if (label.contains('phone') || label.contains('تليفون')) {
      prefixIcon = const Icon(Icons.phone, color: ColorManagers.kBlue);
    } else if (label.contains('name') || label.contains('اسم')) {
      prefixIcon = const Icon(Icons.person, color: ColorManagers.kBlue);
    }

    return TextFormField(
      controller: widget.controller,
      style: TextStyles.regular.copyWith(color: Colors.black),
      obscureText: widget.isPassword ? _obscureText : false,
      autofillHints: widget.isPassword
          ? [AutofillHints.password]
          : label.contains('email') || label.contains('بريد')
          ? [AutofillHints.email]
          : label.contains('phone') || label.contains('تليفون')
          ? [AutofillHints.telephoneNumber]
          : null,
      keyboardType: widget.isPassword
          ? TextInputType.visiblePassword
          : label.contains('email') || label.contains('بريد')
          ? TextInputType.emailAddress
          : label.contains('phone') || label.contains('تليفون')
          ? TextInputType.phone
          : TextInputType.text,
      decoration: InputDecoration(
        labelText: widget.labelName,
        labelStyle: TextStyles.regular.copyWith(color: ColorManagers.kBlue),
        filled: true,
        fillColor:  ColorManagers.kLightBlue,
        prefixIcon: prefixIcon,
        suffixIcon: widget.isPassword
            ? IconButton(
          icon: Icon(
            _obscureText ? Icons.visibility_off : Icons.visibility,
            color: ColorManagers.kBlue,
          ),
          onPressed: () {
            setState(() {
              _obscureText = !_obscureText;
            });
          },
        )
            : null,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.transparent),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: ColorManagers.kBlue,
            width: 2,
          ),
        ),
      ),
    );
  }
}
