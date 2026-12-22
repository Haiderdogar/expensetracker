import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_startup.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../features/google_sign_in/providers/auth_provider.dart';
import '../../../features/wallet_currency/providers/currency_provider.dart';
import '../../../features/wallet_currency/providers/wallet_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/budget_provider.dart';
import '../../../providers/category_provider.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/note_provider.dart';
import '../../../providers/transaction_provider.dart';
import '../../../widgets/app_surfaces.dart';
import '../../app_shell/app_shell_providers.dart';
import 'settings_tile.dart';

class SettingsAccountSection extends ConsumerStatefulWidget {
  const SettingsAccountSection({super.key});

  @override
  ConsumerState<SettingsAccountSection> createState() =>
      _SettingsAccountSectionState();
}

class _SettingsAccountSectionState
    extends ConsumerState<SettingsAccountSection> {
  bool _isDeleting = false;

  @override
  Widget build(BuildContext context) {
    return SettingsTile(
      icon: Icons.person_remove_outlined,
      title: 'Delete account',
      subtitle: 'Permanently remove all your data',
      accentColor: Theme.of(context).colorScheme.error,
      onTap: _isDeleting ? null : () => _confirmAndDelete(context),
      trailing: _isDeleting
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : null,
    );
  }

  Future<void> _confirmAndDelete(BuildContext context) async {
    // ── Step 1: First confirmation dialog ──────────────────────────────────
    final firstConfirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => ActionDialog(
        icon: Icons.warning_amber_rounded,
        title: 'Delete account?',
        destructive: true,
        confirm: 'Continue',
        onConfirm: () => Navigator.pop(ctx, true),
        onCancel: () => Navigator.pop(ctx, false),
        child: const Text(AppStrings.deleteAccountConfirmBody),
      ),
    );

    if (firstConfirmed != true || !context.mounted) return;

    // ── Step 2: Final type-to-confirm dialog ───────────────────────────────
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const _DeleteConfirmDialog(),
    );

    if (confirmed != true || !context.mounted) return;

    // ── Step 3: Perform deletion ───────────────────────────────────────────
    setState(() => _isDeleting = true);

    try {
      final result = await ref
          .read(authControllerProvider.notifier)
          .deleteAccountAndData();

      if (!context.mounted) return;

      switch (result) {
        case DeleteAccountResult.success:
          _invalidateAccountScopedProviders();
          ref.invalidate(appStartupControllerProvider);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppStrings.deleteAccountSuccess),
              backgroundColor: AppColors.incomeGreen,
            ),
          );
          if (context.mounted) {
            context.go(AppRoutes.bootstrap);
          }
        case DeleteAccountResult.incorrectEmail:
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppStrings.deleteAccountWrongEmail)),
          );
        case DeleteAccountResult.reauthFailed:
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppStrings.deleteAccountReauthFailed)),
          );
        case DeleteAccountResult.failed:
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppStrings.deleteAccountFailed)),
          );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  void _invalidateAccountScopedProviders() {
    ref.invalidate(transactionsProvider);
    ref.invalidate(categoriesProvider);
    ref.invalidate(walletsProvider);
    ref.invalidate(budgetsProvider);
    ref.invalidate(notesProvider);
    ref.invalidate(selectedWalletIdProvider);
    ref.invalidate(currencySymbolProvider);
    ref.invalidate(currencyCodeProvider);
    ref.invalidate(currentUserProvider);
    ref.invalidate(currentUserIdProvider);
    ref.invalidate(appShellProfileProvider);
    ref.read(appShellNavigationIndexProvider.notifier).state = 0;
    ref.read(appShellVisitedIndexesProvider.notifier).state = {0};
  }
}

class _DeleteConfirmDialog extends StatefulWidget {
  const _DeleteConfirmDialog();

  @override
  State<_DeleteConfirmDialog> createState() => _DeleteConfirmDialogState();
}

class _DeleteConfirmDialogState extends State<_DeleteConfirmDialog> {
  late final TextEditingController _typeController;
  late final FocusNode _focusNode;
  bool _isMatch = false;

  @override
  void initState() {
    super.initState();
    _typeController = TextEditingController();
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _typeController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged(String value) {
    final matches = value.trim().toUpperCase() == 'DELETE';
    if (_isMatch != matches) {
      setState(() => _isMatch = matches);
    }
  }

  void _handleConfirm() {
    if (!_isMatch) return;
    _focusNode.unfocus();
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return ActionDialog(
      icon: Icons.person_remove_outlined,
      title: 'Confirm deletion',
      destructive: true,
      confirm: 'Delete forever',
      onConfirm: _isMatch ? _handleConfirm : null,
      onCancel: () {
        _focusNode.unfocus();
        Navigator.of(context).pop(false);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Type DELETE to confirm. This action cannot be undone.'),
          const SizedBox(height: 16),
          TextField(
            controller: _typeController,
            focusNode: _focusNode,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            autocorrect: false,
            enableSuggestions: false,
            decoration: const InputDecoration(hintText: 'DELETE'),
            onChanged: _onTextChanged,
            onSubmitted: (_) => _handleConfirm(),
          ),
        ],
      ),
    );
  }
}
