import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:flutter/material.dart';

class NeutralTextField extends StatelessWidget {
  const NeutralTextField({
    super.key,
    required this.labelText,
    this.controller,
    this.focusNode,
  });

  final String labelText;
  final TextEditingController? controller;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final OutlineInputBorder textFieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: KColors.grayLight, width: 1.5),
    );

    return TextField(
      controller: controller,
      focusNode: focusNode,
      style: KTextStyles.regular16.copyWith(color: KColors.grayLightText),
      decoration: InputDecoration(
        labelText: labelText,
        labelStyle: KTextStyles.regular16.copyWith(
          color: KColors.grayLightText,
        ),
        enabledBorder: textFieldBorder,
        focusedBorder: textFieldBorder,
      ),
    );
  }
}
