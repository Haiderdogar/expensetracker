import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/wallet_currency/providers/wallet_provider.dart';
import '../../models/wallet_model.dart';
import 'app_shell_providers.dart';

class AppShellDrawerHeader extends ConsumerWidget {
  const AppShellDrawerHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(appShellProfileProvider).value;
    final wallets = ref.watch(walletsProvider).value ?? const <WalletModel>[];
    final selectedWalletId = ref.watch(selectedWalletIdProvider);
    final selected = wallets.where((w) => w.id == selectedWalletId);
    final walletName = selected.isNotEmpty
        ? selected.first.name
        : (wallets.isNotEmpty ? wallets.first.name : 'Wallet');

    final name = profile?.name ?? '';
    final email = profile?.email ?? '';
    final photoUrl = profile?.photoUrl;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final initials = name.trim().isEmpty
        ? ''
        : name.trim().characters.first.toUpperCase();
    final image = photoUrl != null && Uri.tryParse(photoUrl)?.scheme == 'https'
        ? NetworkImage(photoUrl)
        : null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                foregroundImage: image,
                onForegroundImageError: image == null ? null : (_, _) {},
                backgroundColor: colors.primaryContainer,
                foregroundColor: colors.primary,
                child: initials.isEmpty
                    ? const Icon(Icons.person_outline_rounded)
                    : Text(
                        initials,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 20,
                        ),
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isEmpty ? 'Your account' : name,
                      style: theme.textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (email.isNotEmpty)
                      Text(
                        email,
                        style: theme.textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Icon(
                Icons.account_balance_wallet_outlined,
                size: 19,
                color: colors.primary,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  walletName,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
