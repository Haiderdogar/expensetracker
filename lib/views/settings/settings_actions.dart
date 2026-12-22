import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/utils/app_currency_picker.dart';
import '../../features/wallet_currency/providers/currency_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/database_provider.dart';

class SettingsActions {
  const SettingsActions._();

  static Future<void> chooseCurrency(
    BuildContext context,
    WidgetRef ref,
  ) async {
    await showAppCurrencyPicker(
      selectedCode: ref.read(currencyCodeProvider).value,
      context: context,
      onSelect: (currency) async {
        try {
          final database = ref.read(databaseHelperProvider);
          final userId = ref.read(currentUserIdProvider);
          await Future.wait([
            database.setCurrencySymbol(currency.symbol, userId),
            database.setSetting('currency_code_$userId', currency.code),
            database.setSetting('currency_code', currency.code),
          ]);
          if (!context.mounted) return;
          ref.invalidate(currencySymbolProvider);
          ref.invalidate(currencyCodeProvider);
          if (context.mounted) {
            _message(context, 'Currency changed to ${currency.code}');
          }
        } catch (error) {
          if (context.mounted) _message(context, error.toString());
        }
      },
    );
  }

  static Future<void> toggleBiometric(
    BuildContext context,
    WidgetRef ref,
    bool enabled,
  ) async {
    try {
      if (!enabled) {
        final userId = ref.read(currentUserIdProvider);
        if (userId.isEmpty) {
          _message(context, 'Sign in to change your security settings.');
          return;
        }
        await ref
            .read(secureStorageProvider)
            .setBiometricEnabled(false, userId);
        if (context.mounted) ref.invalidate(biometricEnabledProvider);
        return;
      }
      if (!await ref.read(pinEnabledProvider.future)) {
        if (context.mounted) _message(context, 'Enable PIN lock first');
        return;
      }
      if (!context.mounted) return;
      final controller = ref.read(authControllerProvider.notifier);
      if (!await controller.isBiometricAvailable()) {
        if (context.mounted) {
          _message(context, 'Biometrics are not available on this device');
        }
        return;
      }
      if (!context.mounted) return;
      if (!await controller.promptBiometric(
        reason: 'Confirm biometrics for Expensee',
      )) {
        if (context.mounted) _message(context, 'Biometric setup was cancelled');
        return;
      }
      if (!context.mounted) return;
      if (!await controller.enableBiometricUnlock()) {
        if (context.mounted) {
          _message(context, 'Failed to enable biometric authentication');
        }
        return;
      }
      if (context.mounted) ref.invalidate(biometricEnabledProvider);
    } catch (_) {
      if (context.mounted) {
        _message(context, 'Couldn’t update security settings. Try again.');
      }
    }
  }

  static Future<void> togglePin(
    BuildContext context,
    WidgetRef ref,
    bool enabled,
  ) async {
    try {
      if (enabled) {
        await context.push<void>(AppRoutes.pinSetup);
        if (!context.mounted) return;
        ref.invalidate(pinEnabledProvider);
        ref.invalidate(biometricEnabledProvider);
        return;
      }
      final verified = await context.push<bool>(AppRoutes.pinVerify);
      if (verified == true && context.mounted) {
        await ref.read(authControllerProvider.notifier).disablePin();
      }
    } catch (_) {
      if (context.mounted) {
        _message(context, 'Couldn’t update security settings. Try again.');
      }
    }
  }

  static Future<void> editPin(
    BuildContext context,
    WidgetRef ref,
    bool enabled,
  ) async {
    try {
      if (!enabled) return togglePin(context, ref, true);
      final verified = await context.push<bool>(AppRoutes.pinVerify);
      if (verified == true && context.mounted) {
        await context.push<void>(AppRoutes.pinSetup);
      }
      if (context.mounted) ref.invalidate(pinEnabledProvider);
    } catch (_) {
      if (context.mounted) {
        _message(context, 'Couldn’t update security settings. Try again.');
      }
    }
  }

  static void _message(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}
