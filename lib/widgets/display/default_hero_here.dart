import 'package:flutter/physics.dart';
import 'package:hero_here/hero_here.dart';
import 'package:material_ui/material_ui.dart';

class SpringyHeroHere extends StatelessWidget {
  const SpringyHeroHere({
    required super.key,
    required this.tag,
    required this.child,
  });

  final Object tag;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return HeroHere(
      key: key,
      tag: tag,
      child: child,
    );
  }
}
