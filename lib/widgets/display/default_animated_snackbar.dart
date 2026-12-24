import 'package:animated_snack_bar/animated_snack_bar.dart';
import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

class DefaultAnimatedSnackbar {
  DefaultAnimatedSnackbar({
    String? text,
    Widget? widget,
    IconData? iconData,
    Color backgroundColor = KColors.greenPrimary2,
    Duration stayDuration = const Duration(seconds: 3),
    double distanceFromEdge = 30,
    bool bottom = true,
  }) : assert(text != null || widget != null) {
    _animatedSnackBar = AnimatedSnackBar(
      builder: (context) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: ShapeDecoration(
            color: backgroundColor,
            shape: StadiumBorder(),
            shadows: [
              BoxShadow(
                blurRadius: 4,
                offset: Offset(0, 2),
                color: KColors.shadow,
              ),
            ],
          ),
          child:
              widget ??
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 6,
                children: [
                  if (iconData != null)
                    Icon(iconData, color: KColors.whiteText, fill: 1),
                  Flexible(
                    child: Text(
                      text!,
                      style: KTextStyles.medium16.copyWith(
                        color: KColors.whiteText,
                      ),
                    ),
                  ),
                ],
              ),
        );
      },
      mobileSnackBarPosition: bottom
          ? MobileSnackBarPosition.bottom
          : MobileSnackBarPosition.top,
      mobilePositionSettings: MobilePositionSettings(
        bottomOnAppearance: distanceFromEdge,
        topOnAppearance: distanceFromEdge,
      ),
      animationCurve: Curves.easeOutQuad,
      animationDuration: 250.ms,
      duration: stayDuration,
      snackBarStrategy: RemoveSnackBarStrategy(),
    );
  }

  late AnimatedSnackBar _animatedSnackBar;

  void show(BuildContext context) {
    _animatedSnackBar.show(context);
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void remove() {
    _animatedSnackBar.remove();
  }
}
