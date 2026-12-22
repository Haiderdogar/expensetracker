import 'package:flutter/material.dart';

Duration motionTime(BuildContext context, int ms) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : Duration(milliseconds: ms);

enum MoneyScene { wallet, goal, insights }

/// One pass of pre-rendered geometry. Only decode the active scene. No remote
/// resources, live 3D engine or continuously running animation controller.
class MoneyArt extends StatelessWidget {
  const MoneyArt(this.scene, {super.key, this.animate = true});
  final MoneyScene scene;
  final bool animate;
  @override
  Widget build(BuildContext context) {
    final play =
        animate &&
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled;
    final path = 'assets/${scene.name}';
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: Image.asset(
          play ? '$path-motion.webp' : '$path.webp',
          fit: BoxFit.contain,
          gaplessPlayback: true,
          filterQuality: FilterQuality.medium,
          errorBuilder: (_, _, _) =>
              const Icon(Icons.account_balance_wallet_rounded, size: 48),
        ),
      ),
    );
  }
}

/// Plays on first mount and whenever the active tab changes, keeping its
/// subtree mounted so text, focus, filters and scroll position survive.
class MotionEntrance extends StatefulWidget {
  const MotionEntrance({required this.child, this.trigger, super.key});
  final Widget child;
  final Object? trigger;
  @override
  State<MotionEntrance> createState() => _MotionEntranceState();
}

class _MotionEntranceState extends State<MotionEntrance>
    with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  )..forward();
  late final eased = controller.drive(CurveTween(curve: Curves.easeOutCubic));
  @override
  void didUpdateWidget(MotionEntrance oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger != oldWidget.trigger) controller.forward(from: 0);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return FadeTransition(
      opacity: eased.drive(Tween(begin: .72, end: 1.0)),
      child: SlideTransition(
        position: eased.drive(
          Tween(begin: const Offset(0, .009), end: Offset.zero),
        ),
        child: widget.child,
      ),
    );
  }
}
