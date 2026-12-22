import 'package:expensetracker/app/app_startup.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:local_auth/local_auth.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../widgets/app_surfaces.dart';
import '../../../widgets/custom_button.dart';
import '../../google_sign_in/providers/auth_provider.dart' as auth_provider;
import '../../google_sign_in/providers/auth_provider.dart';
import 'auth_ui_providers.dart';

class AuthFlow {
  const AuthFlow._();

  static bool isCoolingDown(AuthUiState state) {
    final until = state.cooldownUntil;
    return until != null && DateTime.now().isBefore(until);
  }

  static void updatePin(WidgetRef ref, AuthScreenConfig config, String value) {
    final rawPin = value.replaceAll(RegExp(r'[^0-9]'), '');
    final pin = rawPin.length > 4 ? rawPin.substring(0, 4) : rawPin;
    ref.read(authUiStateProvider(config).notifier).state = ref
        .read(authUiStateProvider(config))
        .copyWith(pin: pin);
  }

  static void addDigit(
    BuildContext context,
    WidgetRef ref,
    AuthScreenConfig config,
    String digit,
  ) {
    final state = _refreshCooldown(ref, config);
    if (state.isRecoveringPin || state.isSubmitting || state.isBiometricMode) {
      return;
    }
    if (isCoolingDown(state)) {
      showMessage(context, AppStrings.pinCooldown);
      return;
    }
    if (state.pin.length >= 4) return;
    final controller = ref.read(authPinControllerProvider(config));
    controller.text = state.pin + digit;
    controller.selection = TextSelection.collapsed(
      offset: controller.text.length,
    );
    updatePin(ref, config, controller.text);
    if (controller.text.length == 4) complete(context, ref, config);
  }

  static void backspace(WidgetRef ref, AuthScreenConfig config) {
    final state = ref.read(authUiStateProvider(config));
    if (state.isRecoveringPin ||
        state.isSubmitting ||
        isCoolingDown(state) ||
        state.pin.isEmpty) {
      return;
    }
    final pin = state.pin.substring(0, state.pin.length - 1);
    final controller = ref.read(authPinControllerProvider(config));
    controller.text = pin;
    controller.selection = TextSelection.collapsed(offset: pin.length);
    updatePin(ref, config, pin);
  }

  static void clearPin(WidgetRef ref, AuthScreenConfig config) {
    ref.read(authPinControllerProvider(config)).clear();
    ref.read(authUiStateProvider(config).notifier).state = ref
        .read(authUiStateProvider(config))
        .copyWith(pin: '');
  }

  static Future<void> complete(
    BuildContext context,
    WidgetRef ref,
    AuthScreenConfig config,
  ) async {
    var state = _refreshCooldown(ref, config);
    if (state.isRecoveringPin || state.isSubmitting) return;
    if (state.pin.length != 4) return;
    if (isCoolingDown(state)) {
      showMessage(context, AppStrings.pinCooldown);
      return;
    }
    ref.read(authUiStateProvider(config).notifier).state = state.copyWith(
      isSubmitting: true,
    );
    try {
      if (config.verifyOnly) {
        final ok = await ref
            .read(authControllerProvider.notifier)
            .checkPin(state.pin);
        if (!context.mounted) return;
        if (ok) {
          finish(context);
        } else {
          await wrongPin(context, ref, config);
        }
        return;
      }
      if (config.isSetup) {
        if (!state.isConfirmStep) {
          ref.read(authUiStateProvider(config).notifier).state = state.copyWith(
            firstPin: state.pin,
            isConfirmStep: true,
            pin: '',
          );
          ref.read(authPinControllerProvider(config)).clear();
          return;
        }
        if (state.firstPin == null || state.pin != state.firstPin) {
          ref.read(authUiStateProvider(config).notifier).state = state.copyWith(
            pin: '',
            clearFirstPin: true,
            isConfirmStep: false,
          );
          ref.read(authPinControllerProvider(config)).clear();
          showMessage(context, AppStrings.pinMismatch);
          return;
        }
        await ref.read(authControllerProvider.notifier).setupPin(state.pin);
        if (!context.mounted) return;
        if (config.offerBiometricAfterSetup) {
          try {
            await offerBiometric(context, ref, config);
          } catch (_) {
            if (context.mounted) {
              showMessage(
                context,
                'PIN saved. You can set up biometrics later in Settings.',
              );
            }
          }
        }
        if (!context.mounted) return;
        context.go(AppRoutes.shell);
        return;
      }
      final verified = await ref
          .read(authControllerProvider.notifier)
          .verifyPin(state.pin);
      if (!context.mounted) return;
      if (verified) {
        ref.invalidate(appStartupControllerProvider);
        finish(context);
      } else {
        await wrongPin(context, ref, config);
      }
    } catch (_) {
      if (context.mounted) {
        clearPin(ref, config);
        showMessage(
          context,
          'Unable to verify or save the PIN. Please try again.',
        );
      }
    } finally {
      if (context.mounted) {
        state = ref.read(authUiStateProvider(config));
        ref.read(authUiStateProvider(config).notifier).state = state.copyWith(
          isSubmitting: false,
        );
      }
    }
  }

  static Future<void> wrongPin(
    BuildContext context,
    WidgetRef ref,
    AuthScreenConfig config,
  ) async {
    HapticFeedback.mediumImpact();
    final state = ref.read(authUiStateProvider(config));
    final failures = state.failures + 1;
    final coolingDown = failures >= 5;
    ref.read(authUiStateProvider(config).notifier).state = state.copyWith(
      pin: '',
      failures: failures,
      cooldownUntil: coolingDown
          ? DateTime.now().add(const Duration(seconds: 30))
          : null,
    );
    ref.read(authPinControllerProvider(config)).clear();
    showMessage(
      context,
      coolingDown ? AppStrings.pinCooldown : AppStrings.wrongPin,
    );
  }

  static Future<void> startBiometric(
    BuildContext context,
    WidgetRef ref,
    AuthScreenConfig config,
  ) async {
    if (!config.isUnlock) return;
    final state = ref.read(authUiStateProvider(config));
    if (state.didPromptBiometric) return;
    ref.read(authUiStateProvider(config).notifier).state = state.copyWith(
      didPromptBiometric: true,
    );
    bool enabled;
    try {
      enabled = await ref.read(biometricEnabledProvider.future);
    } catch (_) {
      if (context.mounted) {
        showMessage(context, 'Biometrics are unavailable. Use your PIN.');
      }
      return;
    }
    if (!context.mounted) return;
    if (enabled) await promptBiometric(context, ref, config);
  }

  static Future<void> promptBiometric(
    BuildContext context,
    WidgetRef ref,
    AuthScreenConfig config,
  ) async {
    if (!config.isUnlock || !context.mounted) return;
    final type = await ref
        .read(authControllerProvider.notifier)
        .preferredBiometric();
    if (type == null || !context.mounted) return;
    var state = ref.read(authUiStateProvider(config));
    ref.read(authUiStateProvider(config).notifier).state = state.copyWith(
      isBiometricMode: true,
      biometricType: type,
    );
    bool success;
    try {
      success = await ref
          .read(authControllerProvider.notifier)
          .authenticateWithBiometric();
    } catch (_) {
      success = false;
    }
    if (!context.mounted) return;
    if (success) {
      ref.invalidate(appStartupControllerProvider);
      finish(context);
    } else {
      state = ref.read(authUiStateProvider(config));
      ref.read(authUiStateProvider(config).notifier).state = state.copyWith(
        isBiometricMode: false,
      );
    }
  }

  static void usePin(
    BuildContext context,
    WidgetRef ref,
    AuthScreenConfig config,
  ) {
    final state = ref.read(authUiStateProvider(config));
    ref.read(authUiStateProvider(config).notifier).state = state.copyWith(
      isBiometricMode: false,
    );
  }

  static Future<void> offerBiometric(
    BuildContext context,
    WidgetRef ref,
    AuthScreenConfig config,
  ) async {
    if (!await ref
            .read(authControllerProvider.notifier)
            .isBiometricAvailable() ||
        !context.mounted) {
      return;
    }
    final enable = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SheetHeader(AppStrings.enableBiometricTitle),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Row(
                      children: [
                        SurfaceIcon(Icons.fingerprint_rounded, size: 52),
                        SizedBox(width: 14),
                        Expanded(child: Text(AppStrings.enableBiometricBody)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    CustomButton(
                      label: AppStrings.enableBiometric,
                      onPressed: () => Navigator.pop(sheetContext, true),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(sheetContext, false),
                      child: const Text(AppStrings.notNow),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (enable == true &&
        context.mounted &&
        await ref
            .read(authControllerProvider.notifier)
            .promptBiometric(reason: AppStrings.unlockWithBiometric)) {
      if (!context.mounted) return;
      final enabled = await ref
          .read(authControllerProvider.notifier)
          .enableBiometricUnlock();
      if (!enabled && context.mounted) {
        showMessage(
          context,
          'Unable to enable biometrics. You can try again in Settings.',
        );
      }
    }
  }

  static Future<void> recoverForgottenPin(
    BuildContext context,
    WidgetRef ref,
    AuthScreenConfig config,
  ) async {
    final state = ref.read(authUiStateProvider(config));
    if (state.isRecoveringPin || state.isSubmitting) return;

    _setRecoveryState(ref, config, true);
    showMessage(context, AppStrings.pinRecoveryInProgress);

    var success = false;
    var routeToSetup = false;
    var message = AppStrings.pinRecoveryResetFailed;

    try {
      final controller = ref.read(authControllerProvider.notifier);
      final deviceVerified = await controller
          .authenticateWithDeviceCredential();

      if (deviceVerified == false) {
        message = AppStrings.pinRecoveryDeviceFailed;
      } else {
        final recoveryResult = await controller.reauthenticateForPinReset();
        if (recoveryResult == auth_provider.PinRecoveryResult.incorrectEmail) {
          message = AppStrings.pinRecoveryIncorrectEmail;
        } else if (recoveryResult != auth_provider.PinRecoveryResult.success) {
          message = AppStrings.pinRecoveryGoogleFailed;
        } else if (await controller.disablePin()) {
          success = true;
          routeToSetup = true;
          message = AppStrings.pinRecoverySuccess;
        }
      }
    } catch (e, stackTrace) {
      debugPrint('[AuthFlow] PIN recovery failed: $e\n$stackTrace');
    } finally {
      if (context.mounted) _setRecoveryState(ref, config, false);
    }

    if (!context.mounted) return;
    showMessage(context, message, isSuccess: success);
    if (routeToSetup) {
      ref.invalidate(appStartupControllerProvider);
      context.go(AppRoutes.pinSetup);
    }
  }

  static void _setRecoveryState(
    WidgetRef ref,
    AuthScreenConfig config,
    bool isRecovering,
  ) {
    final notifier = ref.read(authUiStateProvider(config).notifier);
    notifier.state = ref
        .read(authUiStateProvider(config))
        .copyWith(isRecoveringPin: isRecovering);
  }

  static void finish(BuildContext context) {
    if (context.mounted && Navigator.of(context).canPop()) {
      Navigator.of(context).pop(true);
    }
  }

  static void showMessage(
    BuildContext context,
    String message, {
    bool isSuccess = false,
  }) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isSuccess ? Colors.green.shade700 : null,
          duration: const Duration(seconds: 3),
        ),
      );
  }

  static AuthUiState _refreshCooldown(WidgetRef ref, AuthScreenConfig config) {
    final state = ref.read(authUiStateProvider(config));
    final until = state.cooldownUntil;
    if (until == null || DateTime.now().isBefore(until)) return state;
    final refreshed = state.copyWith(failures: 0, clearCooldown: true);
    ref.read(authUiStateProvider(config).notifier).state = refreshed;
    return refreshed;
  }
}
