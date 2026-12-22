import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_strings.dart';
import '../../../widgets/app_surfaces.dart';
import '../providers/auth_flow.dart';
import '../providers/auth_ui_providers.dart';

class AuthHeader extends ConsumerWidget {
  const AuthHeader({super.key, required this.config});

  final AuthScreenConfig config;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(authUiStateProvider(config));
    if (config.isUnlock && !state.didPromptBiometric) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) AuthFlow.startBiometric(context, ref, config);
      });
    }
    final biometricMode = config.isUnlock && state.isBiometricMode;
    final biometricTitle = state.biometricType?.name == 'face'
        ? AppStrings.unlockWithFace
        : AppStrings.unlockWithFingerprint;

    final title = config.verifyOnly
        ? 'Verify your PIN'
        : config.isSetup
        ? (state.isConfirmStep ? 'Confirm your PIN' : 'Create a PIN')
        : 'Enter your PIN';
    final subtitle = config.verifyOnly
        ? 'Enter your current PIN to continue.'
        : config.isSetup
        ? (state.isConfirmStep
              ? 'Enter the same four digits again.'
              : 'Choose four digits to lock Expensee.')
        : 'Unlock Expensee to see your accounts.';
    final theme = Theme.of(context);
    return Column(
      children: [
        SurfaceIcon(
          biometricMode
              ? (state.biometricType?.name == 'face'
                    ? Icons.face_rounded
                    : Icons.fingerprint_rounded)
              : Icons.lock_outline_rounded,
          size: 60,
        ),
        const SizedBox(height: 20),
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(
            biometricMode ? biometricTitle : title,
            style: theme.textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          biometricMode ? 'Verify your identity on this device.' : subtitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            height: 1.5,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (biometricMode) ...[
          const SizedBox(height: 20),
          TextButton.icon(
            onPressed: () => AuthFlow.usePin(context, ref, config),
            icon: const Icon(Icons.dialpad_rounded, size: 18),
            label: const Text(AppStrings.usePin),
          ),
        ],
      ],
    );
  }
}
