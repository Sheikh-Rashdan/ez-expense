import 'package:ez_expense/constants/k_colors.dart';
import 'package:material_ui/material_ui.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.color = KColors.greenPrimary2,
  });

  final Widget label;
  final Widget icon;
  final VoidCallback? onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        foregroundColor: KColors.whiteText,
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
      onPressed: onPressed,
      label: label,
      icon: icon,
      iconAlignment: IconAlignment.end,
    );
  }
}
