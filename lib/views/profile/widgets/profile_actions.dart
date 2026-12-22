import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/app_snackbars.dart';
import '../../../features/wallet_currency/providers/wallet_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/database_provider.dart';
import '../../../widgets/custom_button.dart';
import '../../app_shell/app_shell_providers.dart';
import '../profile_draft_provider.dart';

class ProfileActions extends ConsumerWidget {
  const ProfileActions({super.key, required this.draft});

  final ProfileDraft draft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(profileDraftProvider.notifier);
    if (draft.isEditing) {
      final canSave =
          draft.hasChanges &&
          (draft.walletId == null || draft.walletName.trim().isNotEmpty);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomButton(
            label: 'Save changes',
            isLoading: draft.isSaving,
            onPressed: canSave ? () => _save(context, ref) : null,
          ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: draft.isSaving
                ? null
                : () => controller.state = draft.reverted,
            child: const Text('Cancel'),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomButton(
          label: 'Edit profile',
          icon: Icons.edit_outlined,
          onPressed: () => controller.state = draft.copyWith(isEditing: true),
        ),
        if (!draft.isGoogleAccount) ...[
          const SizedBox(height: 12),
          CustomButton(
            label: 'Connect Google account',
            isOutlined: true,
            onPressed: () => _upgrade(context, ref),
          ),
        ],
      ],
    );
  }

  Future<void> _upgrade(BuildContext context, WidgetRef ref) async {
    final result = await ref
        .read(authControllerProvider.notifier)
        .signInWithGoogle();
    if (!context.mounted) return;
    if (result == GoogleSignInResult.success) {
      ref.read(profileDraftProvider.notifier).state = const ProfileDraft();
      showSuccessSnackBar(context, 'Google account connected successfully');
    } else if (result != GoogleSignInResult.cancelled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to connect your Google account')),
      );
    }
  }

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    if (ref.read(profileDraftProvider).isSaving) return;
    ref.read(profileDraftProvider.notifier).state = draft.copyWith(
      isSaving: true,
    );
    try {
      final name = draft.name.trim();
      final walletName = draft.walletName.trim();
      final userId = ref.read(currentUserIdProvider);
      final helper = ref.read(databaseHelperProvider);
      await helper.setSetting('profile_name_$userId', name);
      if (!draft.isGoogleAccount) {
        await helper.setSetting('profile_email_$userId', '');
      }
      if (!context.mounted) return;
      if (draft.walletId != null && walletName != draft.savedWalletName) {
        final wallets = await ref.read(walletsProvider.future);
        if (!context.mounted) return;
        final wallet = wallets.where((w) => w.id == draft.walletId).firstOrNull;
        if (wallet == null) throw StateError("Wallet unavailable");
        await ref
            .read(walletsProvider.notifier)
            .updateWallet(wallet.copyWith(name: walletName));
      }
      if (!context.mounted) return;
      ref.read(profileDraftProvider.notifier).state = draft.committed;
      ref.invalidate(appShellProfileProvider);
      showSuccessSnackBar(context, 'Profile updated');
    } catch (_) {
      if (context.mounted) {
        ref.read(profileDraftProvider.notifier).state = draft;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Couldn’t save your profile. Try again.'),
          ),
        );
      }
    }
  }
}
