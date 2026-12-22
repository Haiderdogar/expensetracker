import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../widgets/expensee_motion.dart';

class SettingsThemeSection extends ConsumerWidget {
  const SettingsThemeSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(themeModeControllerProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final mode in [
            AppThemeMode.light,
            AppThemeMode.dark,
            AppThemeMode.system,
          ])
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Semantics(
                  button: true,
                  selected: mode == selected,
                  inMutuallyExclusiveGroup: true,
                  child: InkWell(
                    onTap: () async {
                      try {
                        await ref
                            .read(themeModeControllerProvider.notifier)
                            .setMode(mode);
                      } catch (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Theme changed for this session. Couldn’t save your preference.',
                              ),
                            ),
                          );
                        }
                      }
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Column(
                      children: [
                        AnimatedContainer(
                          duration: motionTime(context, 160),
                          height: 76,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(
                              width: 2,
                              color: mode == selected
                                  ? colors.primary
                                  : colors.outlineVariant,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                _MiniScreen(dark: mode == AppThemeMode.dark),
                                if (mode == AppThemeMode.system)
                                  LayoutBuilder(
                                    builder: (_, box) => Align(
                                      alignment: Alignment.centerRight,
                                      child: ClipRect(
                                        child: Align(
                                          alignment: Alignment.centerRight,
                                          widthFactor: .5,
                                          child: SizedBox(
                                            width: box.maxWidth,
                                            child: const _MiniScreen(
                                              dark: true,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          switch (mode) {
                            AppThemeMode.light => 'Light',
                            AppThemeMode.dark => 'Dark',
                            AppThemeMode.system => 'System',
                          },
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: mode == selected
                                ? colors.primary
                                : colors.onSurface,
                            fontWeight: mode == selected
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MiniScreen extends StatelessWidget {
  const _MiniScreen({required this.dark});
  final bool dark;
  @override
  Widget build(BuildContext context) {
    final ink = dark ? const Color(0xffc5d5d0) : const Color(0xff435e55);
    Widget line(double fraction, Color color) => FractionallySizedBox(
      widthFactor: fraction,
      child: Container(
        height: 5,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );
    return Container(
      color: dark ? const Color(0xff19231f) : const Color(0xffeff4f2),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 6,
                backgroundColor: dark
                    ? const Color(0xff6fdcb7)
                    : const Color(0xff00775b),
              ),
              const SizedBox(width: 6),
              Expanded(child: line(.8, ink)),
            ],
          ),
          const SizedBox(height: 9),
          line(1, ink.withValues(alpha: .32)),
          const SizedBox(height: 6),
          line(.65, ink.withValues(alpha: .32)),
        ],
      ),
    );
  }
}
