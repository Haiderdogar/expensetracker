import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'package:flutter/foundation.dart'
    show LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

import 'app.dart';
import 'app/app_bootstrap.dart';
import 'core/auth/google_sign_in_service.dart';
import 'core/router/app_router.dart';
import 'features/app_lock/screens/auth_screen.dart';
import 'core/database/database_helper.dart';
import 'core/security/secure_storage_service.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';

void main() {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['Inter'], license);
  });
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  runApp(
    AppBootstrap(
      initialize: _initializeApp,
      onInitializationFailure: FlutterNativeSplash.remove,
      child: const ProviderScope(child: _AppLifecycle()),
    ),
  );
}

Future<void> _initializeApp() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await GoogleSignInService.ensureInitialized();
  await DatabaseHelper.instance.initializeInstallationIdentity(
    SecureStorageService(),
  );
}

class _AppLifecycle extends ConsumerStatefulWidget {
  const _AppLifecycle();

  @override
  ConsumerState<_AppLifecycle> createState() => _AppLifecycleState();
}

class _AppLifecycleState extends ConsumerState<_AppLifecycle> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(
      onPause: () =>
          ref.read(authControllerProvider.notifier).onAppBackgrounded(),
      onResume: _onResumed,
    );
  }

  bool _presentingLock = false;
  Future<void> _onResumed() async {
    if (_presentingLock) return;
    try {
      await ref.read(authControllerProvider.notifier).onAppResumed();
      if (!mounted ||
          _presentingLock ||
          ref.read(authControllerProvider).value != AuthStatus.pinLocked) {
        return;
      }
      // Bootstrap already renders its own lock. Other routes stay mounted
      // behind an opaque, non-dismissible page until authentication finishes.
      if (appRouter.routerDelegate.currentConfiguration.uri.path ==
          AppRoutes.bootstrap) {
        return;
      }
      final navigator = appRouter.routerDelegate.navigatorKey.currentState;
      if (navigator == null) {
        appRouter.go(AppRoutes.bootstrap);
        return;
      }
      _presentingLock = true;
      try {
        final verified = await showResumeLock(navigator);
        if (mounted &&
            !verified &&
            ref.read(authControllerProvider).value == AuthStatus.pinLocked) {
          appRouter.go(AppRoutes.bootstrap);
        }
      } finally {
        _presentingLock = false;
      }
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'app lifecycle',
          context: ErrorDescription('while restoring the app lock'),
        ),
      );
      if (mounted) {
        ref.invalidate(authControllerProvider);
        appRouter.go(AppRoutes.bootstrap);
      }
    }
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const ExpenseeApp();
}
