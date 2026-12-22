import 'package:flutter/material.dart';

import '../../widgets/expensee_brand.dart';
import 'app_shell_drawer_header.dart';
import 'app_shell_drawer_pages.dart';
import 'app_shell_logout_button.dart';

class AppShellDrawer extends StatelessWidget {
  const AppShellDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Drawer(
      backgroundColor: theme.scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(22)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 10, 8, 12),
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
                          IconButton(
                            tooltip: 'Close menu',
                            icon: const Icon(Icons.close_rounded, size: 22),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ),
                    const AppShellDrawerHeader(),
                    const Divider(indent: 20, endIndent: 20),
                    const SizedBox(height: 12),
                    const AppShellDrawerPages(),
                  ],
                ),
              ),
            ),
            const Divider(indent: 20, endIndent: 20),
            const AppShellLogoutButton(),
          ],
        ),
      ),
    );
  }
}
