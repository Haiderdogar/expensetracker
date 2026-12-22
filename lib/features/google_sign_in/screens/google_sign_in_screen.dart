import 'package:expensetracker/app/app_startup.dart';
import 'package:expensetracker/features/google_sign_in/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../widgets/expensee_motion.dart';

class GoogleSignInScreen extends StatelessWidget {
  const GoogleSignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Container(
        color: theme.scaffoldBackgroundColor,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 10),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 180,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox.square(
                            dimension: 165,
                            child: OrbitArt(MoneyScene.wallet),
                          ),

                          const SizedBox(height: 10),

                          Text(
                            AppStrings.appName,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.8,
                            ),
                          ),

                          const SizedBox(height: 10),

                          Text(
                            'Sign in to set up or restore your wallet.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              height: 1.5,
                              color: colors.onSurface.withValues(alpha: 0.62),
                            ),
                          ),

                          const SizedBox(height: 14),

                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: colors.surface,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: colors.outlineVariant),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(
                                    alpha: isDark ? 0.14 : 0.045,
                                  ),
                                  blurRadius: 28,
                                  offset: const Offset(0, 12),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                _FeatureRow(
                                  icon: Icons.bolt_rounded,
                                  color: const Color(0xFFF59E0B),
                                  title: 'Works Offline',
                                  subtitle:
                                      'Track expenses instantly with local storage',
                                ),
                                const _FeatureDivider(),
                                _FeatureRow(
                                  icon: Icons.sync_rounded,
                                  color: AppColors.primaryEmerald,
                                  title: 'Sync When Online',
                                  subtitle:
                                      'Keep your data synchronized when connected',
                                ),
                                const _FeatureDivider(),
                                _FeatureRow(
                                  icon: Icons.lock_outline_rounded,
                                  color: const Color(0xFF3B82F6),
                                  title: 'Private & Secure',
                                  subtitle:
                                      'Your personal financial data stays protected',
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 18),

                          /*
                           * Only the login button is reactive.
                           */
                          const _GoogleSignInButton(),

                          const SizedBox(height: 22),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.shield_outlined,
                                size: 15,
                                color: colors.onSurface.withValues(alpha: 0.45),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  'Google sign-in requires internet access',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurface.withValues(
                                      alpha: 0.68,
                                    ),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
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
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Theme.of(context).colorScheme.onPrimary,
          disabledBackgroundColor: Theme.of(
            context,
          ).colorScheme.primary.withValues(alpha: 0.55),
          disabledForegroundColor: Theme.of(
            context,
          ).colorScheme.onPrimary.withValues(alpha: 0.85),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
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
              const Icon(Icons.account_circle_rounded, size: 25),
            const SizedBox(width: 11),
            Flexible(
              child: Text(
                isLoading ? 'Signing in...' : 'Continue with Google',
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureDivider extends StatelessWidget {
  const _FeatureDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 52, top: 14, bottom: 14),
      child: Divider(
        height: 1,
        thickness: 1,
        color: Theme.of(context).colorScheme.outlineVariant,
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final colors = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: color.withValues(alpha: 0.08)),
          ),
          child: Icon(icon, color: color, size: 21),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.1,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  height: 1.35,
                  color: colors.onSurface.withValues(alpha: 0.58),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
