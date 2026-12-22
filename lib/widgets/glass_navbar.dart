import 'package:flutter/material.dart';
import '../views/app_shell/app_shell_navigation_metrics.dart';
import 'expensee_motion.dart';

class GlassNavItem {
  const GlassNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
  final IconData icon, activeIcon;
  final String label;
}

class GlassNavbar extends StatelessWidget {
  const GlassNavbar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    required this.bottomPadding,
    required this.action,
  });
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<GlassNavItem> items;
  final double bottomPadding;
  final Widget action;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(
          top: BorderSide(color: scheme.outlineVariant, width: .8),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          key: const ValueKey('glass-navbar-padding'),
          padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPadding),
          child: Container(
            key: const ValueKey('glass-navbar-surface'),
            constraints: const BoxConstraints(
              minHeight: AppShellNavigationMetrics.bottomNavigationBarHeight,
            ),
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i == 2) SizedBox.square(dimension: 48, child: action),
                  Expanded(
                    child: _Destination(
                      item: items[i],
                      selected: i == currentIndex,
                      onTap: () => onTap(i),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Destination extends StatelessWidget {
  const _Destination({
    required this.item,
    required this.selected,
    required this.onTap,
  });
  final GlassNavItem item;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = selected ? scheme.primary : scheme.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: selected ? 1.06 : 1,
                duration: motionTime(context, 180),
                child: Icon(
                  selected ? item.activeIcon : item.icon,
                  color: color,
                  size: 23,
                ),
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  item.label,
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.25,
                    color: color,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
