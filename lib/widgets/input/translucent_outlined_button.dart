import 'package:ez_expense/constants/k_colors.dart';
import 'package:material_ui/material_ui.dart';

class TranslucentOutlinedButton extends StatelessWidget {
  const TranslucentOutlinedButton({
    super.key,
    required this.label,
    this.icon,
    this.color = KColors.purpleSecondary2,
    required this.onPressed,
  });

  final Widget label;
  final Widget? icon;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusGeometry.circular(16),
        ),
        side: BorderSide(width: 2, color: color),
        backgroundColor: color.withAlpha(25),
        foregroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      ),
      onPressed: onPressed,
      label: label,
      icon: icon,
      iconAlignment: IconAlignment.end,
    );
  }
}
