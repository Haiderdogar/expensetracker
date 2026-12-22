import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_strings.dart';
import '../../../widgets/app_surfaces.dart';
import '../../../widgets/expensee_motion.dart';
import '../../google_sign_in/providers/auth_provider.dart';
import '../providers/auth_flow.dart';
import '../providers/auth_ui_providers.dart';

class AuthPinInput extends ConsumerWidget {
  const AuthPinInput({super.key, required this.config});

  final AuthScreenConfig config;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(authUiStateProvider(config));
    final colors = Theme.of(context).colorScheme;
    final biometricEnabled = ref.watch(biometricEnabledProvider).value == true;
    final biometricIcon = state.biometricType?.name == 'face'
        ? Icons.face_rounded
        : Icons.fingerprint_rounded;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.clamp(240.0, 390.0).toDouble();
        final buttonSize = (width * 0.21).clamp(52.0, 76.0).toDouble();
        final gap = (width * 0.05).clamp(10.0, 18.0).toDouble();

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!state.isBiometricMode)
              _PinIndicators(
                pin: state.pin,
                isSubmitting: state.isSubmitting,
                colors: colors,
              ),
            const SizedBox(height: 30),
            Visibility(
              visible: !state.isBiometricMode,
              maintainState: true,
              child: _NumberPad(
                config: config,
                buttonSize: buttonSize,
                gap: gap,
                biometricEnabled: biometricEnabled,
                biometricIcon: biometricIcon,
              ),
            ),
            if (state.isRecoveringPin) ...[
              const SizedBox(height: 18),
              const LinearProgressIndicator(minHeight: 3),
              const SizedBox(height: 8),
              Text(
                AppStrings.pinRecoveryInProgress,
                style: TextStyle(color: colors.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        );
      },
    );
  }
}

class _NumberPad extends ConsumerWidget {
  const _NumberPad({
    required this.config,
    required this.buttonSize,
    required this.gap,
    required this.biometricEnabled,
    required this.biometricIcon,
  });

  final AuthScreenConfig config;
  final double buttonSize;
  final double gap;
  final bool biometricEnabled;
  final IconData biometricIcon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(authUiStateProvider(config));
    final disabled = state.isRecoveringPin || state.isSubmitting;
    final digits = ['1', '2', '3', '4', '5', '6', '7', '8', '9'];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var row = 0; row < 3; row++)
          Padding(
            padding: EdgeInsets.only(bottom: gap),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var column = 0; column < 3; column++)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: gap / 2),
                    child: _PadButton(
                      size: buttonSize,
                      label: digits[row * 3 + column],
                      enabled: !disabled,
                      onTap: () => AuthFlow.addDigit(
                        context,
                        ref,
                        config,
                        digits[row * 3 + column],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: buttonSize + gap,
              child: config.isUnlock && biometricEnabled
                  ? Center(
                      child: _PadButton(
                        size: buttonSize,
                        icon: biometricIcon,
                        enabled: !disabled,
                        onTap: () =>
                            AuthFlow.promptBiometric(context, ref, config),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: gap / 2),
              child: _PadButton(
                size: buttonSize,
                label: '0',
                enabled: !disabled,
                onTap: () => AuthFlow.addDigit(context, ref, config, '0'),
              ),
            ),
            SizedBox(
              width: buttonSize + gap,
              child: Align(
                alignment: Alignment.center,
                child: _PadButton(
                  size: buttonSize,
                  icon: Icons.backspace_outlined,
                  enabled: !disabled,
                  onTap: () => AuthFlow.backspace(ref, config),
                ),
              ),
            ),
          ],
        ),
        if (config.isUnlock) ...[
          const SizedBox(height: 14),
          if (state.isRecoveringPin)
            const Text('Verifying...')
          else
            TextButton(
              onPressed: () => _showForgotPinDialog(context, ref),
              child: const Text('Forgot PIN?'),
            ),
        ],
      ],
    );
  }

  Future<void> _showForgotPinDialog(BuildContext context, WidgetRef ref) async {
    final reset = await confirmAction(
      context,
      title: 'Forgot PIN?',
      confirm: 'Reset PIN',
      icon: Icons.lock_reset_rounded,
      destructive: false,
      message:
          'Verify this device and your Google account to create a new PIN. Your expense data will stay intact.',
    );
    if (context.mounted && reset) {
      AuthFlow.recoverForgottenPin(context, ref, config);
    }
  }
}

class _PadButton extends StatelessWidget {
  const _PadButton({
    required this.size,
    required this.enabled,
    required this.onTap,
    this.label,
    this.icon,
  });

  final double size;
  final bool enabled;
  final VoidCallback onTap;
  final String? label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      enabled: enabled,
      excludeSemantics: true,
      label:
          label ??
          (icon == Icons.backspace_outlined
              ? 'Delete digit'
              : 'Biometric authentication'),
      onTap: enabled ? onTap : null,
      child: Material(
        color: icon == null
            ? colors.surfaceContainerHighest.withValues(
                alpha: enabled ? .8 : .4,
              )
            : Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: enabled
              ? () {
                  HapticFeedback.selectionClick();
                  onTap();
                }
              : null,
          child: SizedBox.square(
            dimension: size,
            child: Center(
              child: icon != null
                  ? Icon(icon, size: 26, color: colors.onSurface)
                  : FittedBox(
                      child: Text(
                        label!,
                        style: TextStyle(
                          fontSize: size * .38,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PinIndicators extends StatelessWidget {
  const _PinIndicators({
    required this.pin,
    required this.isSubmitting,
    required this.colors,
  });

  final String pin;
  final bool isSubmitting;
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    if (isSubmitting) {
      return const SizedBox(
        height: 28,
        width: 28,
        child: CircularProgressIndicator(strokeWidth: 2.5),
      );
    }

    return Semantics(
      label: '${pin.length} of 4 digits entered',
      child: SizedBox(
        height: 28,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(4, (index) {
            final filled = index < pin.length;
            return AnimatedContainer(
              duration: motionTime(context, 140),
              curve: Curves.easeOut,
              width: 16,
              height: 16,
              margin: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: filled ? colors.primary : Colors.transparent,
                border: Border.all(
                  color: filled ? colors.primary : colors.outline,
                  width: 1.5,
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
