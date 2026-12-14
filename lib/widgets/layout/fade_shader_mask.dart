import 'package:material_ui/material_ui.dart';

class FadeShaderMask extends StatelessWidget {
  const FadeShaderMask({
    super.key,
    required this.child,
    this.axis = Axis.vertical,
    this.ratio = 0.1,
  }) : assert(ratio >= 0 && ratio <= 1);

  final Widget child;
  final Axis axis;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) => LinearGradient(
        colors: [
          Colors.transparent,
          Colors.black,
          Colors.black,
          Colors.transparent,
        ],
        stops: [0, ratio, 1 - ratio, 1],
        begin: axis == Axis.vertical
            ? AlignmentGeometry.topCenter
            : AlignmentGeometry.centerLeft,
        end: axis == Axis.vertical
            ? AlignmentGeometry.bottomCenter
            : AlignmentGeometry.centerRight,
      ).createShader(bounds),
      child: child,
    );
  }
}
