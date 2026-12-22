import 'package:flutter/material.dart';

/// Preserve each category hue, adjusting contrast for small icons.
class CategoryBadge extends StatelessWidget {
  const CategoryBadge({
    required this.color,
    required this.icon,
    this.size = 42,
    super.key,
  });
  final Color color;
  final IconData icon;
  final double size;
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final hsl = HSLColor.fromColor(color);
    final tint = hsl
        .withSaturation(hsl.saturation.clamp(.12, .64))
        .withLightness(dark ? 0.74 : .34)
        .toColor();
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: Color.alphaBlend(
        tint.withValues(alpha: dark ? 0.17 : .105),
        Theme.of(context).scaffoldBackgroundColor,
      ),
      child: Icon(icon, color: tint, size: size * .48),
    );
  }
}
