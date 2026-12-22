import 'package:expensetracker/features/app_lock/providers/auth_flow.dart';
import 'package:expensetracker/features/app_lock/providers/auth_ui_providers.dart';
import 'package:expensetracker/features/app_lock/widgets/auth_header.dart';
import 'package:expensetracker/features/app_lock/widgets/auth_pin_input.dart';
import 'package:flutter/material.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({
    super.key,
    this.isSetup = false,
    this.verifyOnly = false,
    this.offerBiometricAfterSetup = false,

    /// When true the screen is shown as a logout confirmation step.
    /// A clearly labelled AppBar with a cancel/back button is always shown.
    this.isLogoutConfirmation = false,
  });

  final bool isSetup;
  final bool verifyOnly;
  final bool offerBiometricAfterSetup;
  final bool isLogoutConfirmation;

  @override
  Widget build(BuildContext context) {
    final config = AuthScreenConfig(
      isSetup: isSetup,
      verifyOnly: verifyOnly,
      offerBiometricAfterSetup: offerBiometricAfterSetup,
    );

    AppBar? appBar;
    if (isLogoutConfirmation) {
      // Always show a prominent AppBar for logout confirmation so the user can
      // clearly cancel and return to the previous screen.
      appBar = AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Cancel logout',
          onPressed: () => Navigator.of(context).pop(false),
        ),
        title: const Text('Confirm logout'),
        centerTitle: true,
      );
    } else if ((isSetup || verifyOnly) && Navigator.of(context).canPop()) {
      appBar = AppBar(backgroundColor: Colors.transparent, elevation: 0);
    }

    return Scaffold(
      appBar: appBar,
      body: SafeArea(child: _AuthScreenBody(config: config)),
    );
  }
}

/// Keep the underlying route and its unsaved fields alive across a resume lock.
/// Only the verified programmatic pop can dismiss this screen.
Future<bool> showResumeLock(NavigatorState navigator) async {
  return await navigator.push<bool>(
        PageRouteBuilder<bool>(
          settings: const RouteSettings(name: 'resume-lock'),
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (_, _, _) =>
              const PopScope<bool>(canPop: false, child: AuthScreen()),
        ),
      ) ??
      false;
}

class _AuthScreenBody extends StatelessWidget {
  const _AuthScreenBody({required this.config});

  final AuthScreenConfig config;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight > 40
                  ? constraints.maxHeight - 40
                  : 0,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AuthHeader(config: config),
                    const SizedBox(height: 20),
                    AuthPinInput(config: config),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
