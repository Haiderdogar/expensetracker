import 'package:flutter/material.dart';

import '../../widgets/expensee_brand.dart';
import 'app_shell_drawer_header.dart';
import 'app_shell_drawer_pages.dart';
import 'app_shell_drawer_section_title.dart';
import 'app_shell_logout_button.dart';

class AppShellDrawer extends StatelessWidget {
  const AppShellDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Drawer(
      backgroundColor: theme.scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: MediaQuery.paddingOf(context).top),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 14, 8),
            child: Row(
              children: [
                const Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: ExpenseeBrand(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Close button
                SizedBox(
                  width: 34,
                  height: 34,
                  child: IconButton(
                    icon: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: colors.onSurfaceVariant,
                    ),
                    padding: EdgeInsets.zero,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ],
            ),
          ),
          // ── Profile card ───────────────────────────────────────────
          const AppShellDrawerHeader(),
          const SizedBox(height: 16),
          // ── Section label ──────────────────────────────────────────
          const AppShellDrawerSectionTitle(),
          const SizedBox(height: 8),
          // ── Nav items ──────────────────────────────────────────────
          const Expanded(child: AppShellDrawerPages()),
          // ── Logout ─────────────────────────────────────────────────
          const AppShellLogoutButton(),
        ],
      ),
    );
  }
}
