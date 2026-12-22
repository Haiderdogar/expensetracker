import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../features/wallet_currency/providers/currency_provider.dart';
import '../../../providers/auth_provider.dart';
import '../settings_actions.dart';
import 'settings_tile.dart';

class SettingsCurrencySection extends ConsumerWidget {
  const SettingsCurrencySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final symbol = ref.watch(currencySymbolProvider);
    final code = ref.watch(currencyCodeProvider);
    return symbol.when(
      loading: () => const ListTile(
        leading: Icon(Icons.money_rounded),
        title: Text('Currency: ...'),
        trailing: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (error, _) => SettingsTile(
        icon: Icons.currency_exchange_rounded,
        title: 'Couldn’t load currency',
        subtitle: 'Tap to retry',
        onTap: () => ref.invalidate(currencySymbolProvider),
      ),
      data: (symbol) => SettingsTile(
        icon: Icons.currency_exchange_rounded,
        title: 'Currency',
        subtitle: code.value == null ? symbol : '${code.value}  ·  $symbol',
        onTap: () => SettingsActions.chooseCurrency(context, ref),
      ),
    );
  }
}
