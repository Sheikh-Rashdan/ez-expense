import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class NeutralTextField extends StatelessWidget {
  const NeutralTextField({
    super.key,
    required this.labelText,
    this.prefixIconData,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.errorText,
    this.maxLines = 1,
    this.keyboardType,
    this.inputFormatters,
  });

  final String labelText;
  final IconData? prefixIconData;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final String? errorText;
  final int maxLines;
  final TextInputType? keyboardType;
  final List<FilteringTextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    final OutlineInputBorder textFieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: context.kColors.gray, width: 1.5),
    );
    final OutlineInputBorder errorTextFieldBorder = textFieldBorder.copyWith(
      borderSide: BorderSide(color: KColors.pinkSecondary2, width: 3),
    );

    return TextField(
      controller: controller,
      focusNode: focusNode,
      style: KTextStyles.regular16.copyWith(color: context.kColors.grayText),
      decoration: InputDecoration(
        labelText: labelText,
        labelStyle: KTextStyles.regular16.copyWith(
          color: context.kColors.grayText,
        ),
        alignLabelWithHint: true,
        prefixIcon: prefixIconData != null
            ? Icon(prefixIconData, color: context.kColors.grayText)
            : null,
        enabledBorder: textFieldBorder,
        focusedBorder: textFieldBorder,
        errorBorder: errorTextFieldBorder,
        focusedErrorBorder: errorTextFieldBorder,
        errorText: errorText,
        errorStyle: KTextStyles.medium12.copyWith(
          color: KColors.pinkSecondary2,
        ),
      ),
      maxLines: maxLines,
      onChanged: onChanged,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
    );
  }
}
