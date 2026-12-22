import 'package:expensetracker/app/app_startup.dart';
import 'package:expensetracker/features/google_sign_in/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

import '../../../widgets/expensee_brand.dart';

class GoogleSignInScreen extends StatelessWidget {
  const GoogleSignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: box.maxHeight),
                child: Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 480),
                    padding: const EdgeInsets.fromLTRB(24, 30, 24, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: ExpenseeBrand(),
                        ),
                        const SizedBox(height: 50),
                        Text(
                          'Sign in to your wallet',
                          style: theme.textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Use your Google account to create a wallet or open one you’ve used before.',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colors.onSurfaceVariant,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 38),
                        for (final item in [
                          (
                            Icons.cloud_done_outlined,
                            'Sync across devices',
                            'Open the same wallet on another phone.',
                          ),
                          (
                            Icons.wifi_off_rounded,
                            'Keep tracking offline',
                            'Changes sync when you reconnect.',
                          ),
                        ])
                          Padding(
                            padding: const EdgeInsets.only(bottom: 24),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(item.$1, color: colors.primary, size: 23),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.$2,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 15,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        item.$3,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: colors.onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 30),
                        const _GoogleSignInButton(),
                        const SizedBox(height: 16),
                        Text(
                          'You’ll need an internet connection to sign in.',
                          style: theme.textTheme.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/*
 * Only this widget manages the sign-in interaction.
 *
 * The complete GoogleSignInScreen does not rebuild when authentication
 * state changes.
 */
class _GoogleSignInButton extends ConsumerStatefulWidget {
  const _GoogleSignInButton();

  @override
  ConsumerState<_GoogleSignInButton> createState() =>
      _GoogleSignInButtonState();
}

class _GoogleSignInButtonState extends ConsumerState<_GoogleSignInButton> {
  bool _isSigningIn = false;

  @override
  Widget build(BuildContext context) {
    final isLoading = _isSigningIn;

    Future<void> handleGoogleSignIn() async {
      if (_isSigningIn) {
        return;
      }

      setState(() {
        _isSigningIn = true;
      });

      try {
        /*
         * First check REAL internet access.
         *
         * connectivity_plus only tells us whether an interface such
         * as Wi-Fi/mobile is available. It does not guarantee actual
         * internet access.
         */
        final hasInternet = await InternetConnection().hasInternetAccess;

        if (!hasInternet) {
          if (!context.mounted) {
            return;
          }

          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text(
                  'No internet connection. Please connect to Wi-Fi or mobile data and try again.',
                ),
                behavior: SnackBarBehavior.floating,
              ),
            );

          return;
        }

        /*
         * Start Google authentication.
         *
         * The native Google account chooser appears here. No Flutter dialog
         * is pushed so the chooser is the only account-selection UI and this
         * screen remains underneath it.
         */
        final result = await ref
            .read(authControllerProvider.notifier)
            .signInWithGoogle();

        if (!context.mounted) {
          return;
        }

        /*
         * Success.
         *
         * AuthController has already:
         *
         * 1. Authenticated Firebase
         * 2. Created/initialized the local user
         * 3. Saved the Google profile
         * 4. Saved the local login session
         * 5. Changed AuthStatus to authenticated
         *
         * Open wallet and currency setup immediately after authentication.
         */
        if (result == GoogleSignInResult.success) {
          ref.invalidate(appStartupControllerProvider);
          return;
        }

        String message;

        switch (result) {
          case GoogleSignInResult.cancelled:
            message = 'Google Sign-In was cancelled.';

          case GoogleSignInResult.configurationError:
            message =
                'Google Sign-In configuration error. Please check your Firebase and OAuth configuration.';

          case GoogleSignInResult.noInternet:
            message = 'No internet connection. Please check your network.';

          case GoogleSignInResult.failed:
            message =
                ref
                    .read(authControllerProvider.notifier)
                    .lastGoogleSignInError ??
                'Google Sign-In failed. Please try again.';

          case GoogleSignInResult.success:
            message = 'Google Sign-In successful.';
        }

        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(message),
              behavior: SnackBarBehavior.floating,
            ),
          );
      } catch (error) {
        if (!context.mounted) {
          return;
        }

        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                'Unable to start Google Sign-In. Please try again. ($error)',
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
      } finally {
        if (mounted) {
          setState(() {
            _isSigningIn = false;
          });
        }
      }
    }

    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          side: const BorderSide(color: Color(0xff747775)),
          foregroundColor: const Color(0xff1f1f1f),
          disabledBackgroundColor: Theme.of(
            context,
          ).colorScheme.primary.withValues(alpha: 0.55),
          disabledForegroundColor: Theme.of(
            context,
          ).colorScheme.onPrimary.withValues(alpha: 0.85),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        onPressed: isLoading ? null : handleGoogleSignIn,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isLoading)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            else
              Image.asset(
                'assets/google-g.png',
                width: 20,
                height: 20,
                excludeFromSemantics: true,
              ),
            const SizedBox(width: 11),
            Flexible(
              child: Text(
                isLoading ? 'Signing in...' : 'Continue with Google',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
