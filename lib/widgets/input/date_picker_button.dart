import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' show DateFormat;

class DatePickerButton extends StatelessWidget {
  const DatePickerButton({
    super.key,
    required this.selectedDate,
    required this.onPressed,
    this.missingDateText = "Date",
    this.compact = false,
    this.white = false,
  });

  final DateTime? selectedDate;
  final VoidCallback onPressed;
  final String missingDateText;
  final bool compact;
  final bool white;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusGeometry.circular(10),
        ),
        side: BorderSide(
          width: 1.5,
          color: white ? KColors.whiteText : context.kColors.gray,
        ),
        visualDensity: VisualDensity(
          vertical: VisualDensity.maximumDensity * (compact ? 0.4 : 0.75),
        ),
      ),
      icon: Icon(
        Icons.calendar_month_rounded,
        color: white ? KColors.whiteText : context.kColors.grayText,
      ),
      label: Text(
        selectedDate == null
            ? missingDateText
            : compact
            ? "${DateFormat("dd MMM").format(selectedDate!)} ’${DateFormat("yy").format(selectedDate!)}"
            : DateFormat("dd MMMM yyyy").format(selectedDate!),
        style: KTextStyles.regular16.copyWith(
          color: white ? KColors.whiteText : context.kColors.grayText,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
