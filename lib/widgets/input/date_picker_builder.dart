import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:material_ui/material_ui.dart';

class DatePickerBuilder extends StatelessWidget {
  const DatePickerBuilder({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: KColors.whiteText,
            backgroundColor: KColors.greenPrimary2,
            visualDensity: VisualDensity.compact,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
        inputDecorationTheme: InputDecorationThemeData(
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(width: 1.5, color: context.kColors.gray),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(width: 1.5, color: context.kColors.gray),
          ),
          labelStyle: KTextStyles.regular16.copyWith(
            color: context.kColors.grayText,
          ),
        ),
        textTheme: Theme.of(context).textTheme.copyWith(
          bodyLarge: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: context.kColors.grayText),
        ),
      ),
      child: child,
    );
  }
}
