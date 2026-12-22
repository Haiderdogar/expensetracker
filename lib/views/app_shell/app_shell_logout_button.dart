import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_startup.dart';
import '../../core/constants/app_strings.dart';
import '../../core/router/app_router.dart';
import '../../core/utils/global_keys.dart';
import '../../features/wallet_currency/providers/currency_provider.dart';
import '../../features/wallet_currency/providers/wallet_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/budget_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/database_provider.dart';
import '../../providers/note_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../widgets/app_surfaces.dart';
import 'app_shell_providers.dart';

enum _LogoutChoice { cancel, logout }

class AppShellLogoutButton extends ConsumerWidget {
  const AppShellLogoutButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busy = ref.watch(appShellLogoutInProgressProvider);
    return ListTile(
      contentPadding: const EdgeInsets.fromLTRB(24, 4, 20, 12),
      leading: const Icon(Icons.logout_rounded),
      title: const Text(AppStrings.logout),
      onTap: busy ? null : () => _logout(context),
      trailing: busy
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : null,
    );
  }

  Future<void> _logout(BuildContext context) async {
    // ── Step 1: Show confirmation dialog ──────────────────────────────────
    final choice = await showDialog<_LogoutChoice>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => ActionDialog(
        icon: Icons.logout_rounded,
        title: 'Log out of Expensee?',
        confirm: AppStrings.logout,
        onCancel: () => Navigator.pop(ctx, _LogoutChoice.cancel),
        onConfirm: () => Navigator.pop(ctx, _LogoutChoice.logout),
        child: const Text(AppStrings.logoutConfirmation),
      ),
    );

    if (choice != _LogoutChoice.logout || !context.mounted) return;

    // Closing the drawer disposes its widget. Use its owning scaffold and
    // container for the verification route and all subsequent work.
    final owner = appShellScaffoldKey.currentContext ?? context;
    if (!owner.mounted) return;
    final container = ProviderScope.containerOf(owner, listen: false);
    final router = GoRouter.of(owner);
    final messenger = ScaffoldMessenger.of(owner);
    final busy = container.listen(appShellLogoutInProgressProvider, (_, _) {});
    if (busy.read()) {
      busy.close();
      return;
    }
    container.read(appShellLogoutInProgressProvider.notifier).state = true;
    try {
      final storage = container.read(secureStorageProvider);
      final userId = container.read(currentUserIdProvider);
      final pinOn = await storage.hasConfiguredPinLock(userId);
      final biometricOn = await storage.hasConfiguredBiometricLock(userId);
      if (!owner.mounted) return;
      if (pinOn || biometricOn) {
        final verified =
            biometricOn &&
            await container
                .read(authControllerProvider.notifier)
                .promptBiometric(reason: 'Confirm logout');
        if (!owner.mounted) return;
        if (!verified) {
          appShellScaffoldKey.currentState?.closeDrawer();
          if (await router.push<bool>(AppRoutes.logoutVerify) != true ||
              !owner.mounted) {
            return;
          }
        }
      }
      if (container.read(currentUserIdProvider) != userId) return;
      appShellScaffoldKey.currentState?.closeDrawer();
      await container.read(authControllerProvider.notifier).signOut();
      if (!owner.mounted) return;
      _invalidateAccountScopedProviders(container);
      container.invalidate(appStartupControllerProvider);
      router.go(AppRoutes.bootstrap);
    } catch (_) {
      if (messenger.mounted) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Couldn’t log out. Please try again.')),
        );
      }
    } finally {
      if (owner.mounted) {
        container.read(appShellLogoutInProgressProvider.notifier).state = false;
      }
      busy.close();
    }
  }

  void _invalidateAccountScopedProviders(ProviderContainer ref) {
    ref.invalidate(transactionsProvider);
    ref.invalidate(categoriesProvider);
    ref.invalidate(walletsProvider);
    ref.invalidate(budgetsProvider);
    ref.invalidate(notesProvider);
    ref.invalidate(selectedWalletIdProvider);
    ref.invalidate(currencySymbolProvider);
    ref.invalidate(currencyCodeProvider);
    ref.invalidate(appShellProfileProvider);
    ref.read(appShellNavigationIndexProvider.notifier).state = 0;
    ref.read(appShellVisitedIndexesProvider.notifier).state = {0};
  }
}
