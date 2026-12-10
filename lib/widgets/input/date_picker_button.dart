import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

class DatePickerButton extends StatelessWidget {
  const DatePickerButton({
    super.key,
    required this.selectedDate,
    required this.onPressed,
  });

  final DateTime? selectedDate;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusGeometry.circular(10),
        ),
        side: BorderSide(width: 1.5, color: KColors.grayLight),
        visualDensity: VisualDensity(
          vertical: VisualDensity.maximumDensity * 0.75,
        ),
      ),
      icon: Icon(Icons.calendar_today_rounded),
      label: Text(
        selectedDate == null
            ? "Date"
            : DateFormat("dd MMMM yyyy").format(selectedDate!),
        style: KTextStyles.regular16.copyWith(color: KColors.grayLightText),
      ),
    );
  }
}
