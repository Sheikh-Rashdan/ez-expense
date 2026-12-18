import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:ez_expense/widgets/container/white_card.dart';
import 'package:material_ui/material_ui.dart';

class LabelledWhiteCard extends StatelessWidget {
  const LabelledWhiteCard({
    super.key,
    this.child,
    required this.labelString,
    this.labelColor = KColors.greenPrimary2,
    this.borderRadius = 10,
    this.padding = const EdgeInsets.all(10),
  });

  final String labelString;
  final Color labelColor;
  final Widget? child;
  final double borderRadius;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Padding(
          padding: EdgeInsetsGeometry.only(top: 14),
          child: WhiteCard(
            borderRadius: borderRadius,
            padding: padding,
            child: child,
          ),
        ),
        Container(
          margin: EdgeInsets.symmetric(horizontal: 16),
          padding: EdgeInsets.symmetric(horizontal: 24),
          decoration: ShapeDecoration(
            color: labelColor,
            shape: StadiumBorder(),
            shadows: const [
              BoxShadow(
                blurRadius: 8,
                offset: Offset(0, 2),
                color: KColors.shadow,
              ),
            ],
          ),
          child: Text(labelString, style: KTextStyles.regular16),
        ),
      ],
    );
  }
}
