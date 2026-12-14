import 'package:ez_expense/constants/k_colors.dart';
import 'package:material_ui/material_ui.dart';

class AppbarContainer extends StatelessWidget {
  const AppbarContainer({
    super.key,
    this.child,
    this.topPadding = 8,
    this.bottomPadding = 32,
  });

  final Widget? child;
  final double topPadding;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: KColors.greenGradientList,
          stops: [0, 0.7, 1],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.elliptical(60, 30)),
        boxShadow: [
          BoxShadow(
            offset: Offset(0, 4),
            blurRadius: 10,
            color: KColors.shadow,
          ),
        ],
      ),
      padding: EdgeInsets.only(
        right: 24,
        left: 24,
        top: topPadding,
        bottom: bottomPadding,
      ),
      child: child,
    );
  }
}
