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
      flightAnimationControllerFactory: (vsync, duration) {
        return AnimationController.unbounded(
          vsync: vsync,
          duration: duration,
          reverseDuration: duration,
        );
      },
      flightAnimationFactory: (controller) => controller,
      forwardFlightAnimation: (controller, {from}) {
        return controller.animateWith(
          SpringSimulation(
            SpringDescription.withDampingRatio(mass: 1, stiffness: 250),
            from ?? controller.value,
            1.0,
            controller.velocity,
          ),
        );
      },
      reverseFlightAnimation: (controller, {from}) {
        return controller.animateBackWith(
          SpringSimulation(
            SpringDescription.withDampingRatio(mass: 1, stiffness: 250),
            from ?? controller.value,
            0.0,
            controller.velocity,
          ),
        );
      },
      child: child,
    );
  }
}

class ClippedHeroHereSwitcher extends StatelessWidget {
  const ClippedHeroHereSwitcher({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return HeroHereSwitcher(
      layoutBuilder: (child, sky) => Stack(
        children: [
          child,
          Positioned.fill(child: ClipRRect(child: sky)),
        ],
      ),
      child: child,
    );
  }
}
