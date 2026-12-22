import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/utils/global_keys.dart';
import '../../../widgets/expensee_brand.dart';
import '../../app_shell/app_shell_providers.dart';

class DashboardAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const DashboardAppBar({super.key});
  @override
  Size get preferredSize => const Size.fromHeight(64);
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(appShellProfileProvider).value?.name.trim() ?? '';
    final colors = Theme.of(context).colorScheme;
    return AppBar(
      automaticallyImplyLeading: false,
      toolbarHeight: 64,
      titleSpacing: 20,
      title: const FittedBox(fit: BoxFit.scaleDown, child: ExpenseeBrand()),
      actions: [
        IconButton(
          tooltip: 'Settings',
          icon: const Icon(Icons.settings_outlined, size: 22),
          onPressed: () => context.push(AppRoutes.settings),
        ),
        IconButton(
          tooltip: 'Menu',
          onPressed: () => appShellScaffoldKey.currentState?.openDrawer(),
          icon: CircleAvatar(
            radius: 17,
            backgroundColor: colors.primaryContainer,
            foregroundColor: colors.onPrimaryContainer,
            child: name.isEmpty
                ? const Icon(Icons.person_outline, size: 20)
                : Text(
                    name.characters.first.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 12),
      ],
    );
  }
}
