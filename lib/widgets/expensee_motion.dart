import 'dart:math' as math;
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

/// Decorative orbital lines and highlights settle when the illustration lands.
class OrbitArt extends StatelessWidget {
  const OrbitArt(
    this.scene, {
    super.key,
    this.active = true,
    this.inverse = false,
  });
  final MoneyScene scene;
  final bool active, inverse;
  @override
  Widget build(BuildContext context) {
    final color = inverse
        ? Colors.white
        : Theme.of(context).colorScheme.primary;
    final play = active && !MediaQuery.disableAnimationsOf(context);
    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        key: ValueKey(play),
        tween: Tween(begin: play ? 0.0 : 1.0, end: 1.0),
        duration: motionTime(context, 1650),
        curve: Curves.easeOutCubic,
        builder: (context, t, child) =>
            CustomPaint(painter: _OrbitPainter(t, color), child: child),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: MoneyArt(scene, animate: active),
        ),
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  const _OrbitPainter(this.t, this.color);
  final Color color;
  final double t;
  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.shortestSide;
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(unit);
    canvas.rotate(-.35 - (1 - t) * .45);
    final line = Paint()
      ..color = color.withValues(alpha: .21)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .004;
    for (final h in [.52, .82]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 1.04, height: h),
        line,
      );
    }
    for (final point in const [
      Offset(-.4, -.28),
      Offset(.37, .31),
      Offset(.43, -.18),
    ]) {
      canvas.save();
      canvas.translate(point.dx, point.dy);
      canvas.rotate(.35 + t * math.pi);
      final r = .035 * (1 + math.sin(t * math.pi));
      final path = Path()..moveTo(0, -r);
      for (var j = 0; j < 4; j++) {
        final a = math.pi * j / 2;
        path.quadraticBezierTo(0, 0, r * math.cos(a), r * math.sin(a));
      }
      canvas.drawPath(path, Paint()..color = color.withValues(alpha: .83));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_OrbitPainter previous) =>
      previous.t != t || previous.color != color;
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
    duration: const Duration(milliseconds: 330),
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
      opacity: eased.drive(Tween(begin: .45, end: 1.0)),
      child: SlideTransition(
        position: eased.drive(
          Tween(begin: const Offset(0, .022), end: Offset.zero),
        ),
        child: widget.child,
      ),
    );
  }
}
