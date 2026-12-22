import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../widgets/startup_status.dart';

/// Keeps the application behind its required startup prerequisites.
class AppBootstrap extends StatefulWidget {
  const AppBootstrap({
    super.key,
    required this.initialize,
    required this.child,
    this.onInitializationFailure,
  });

  final Future<void> Function() initialize;
  final Widget child;

  /// Called after the error screen is rendered, for example to remove a
  /// preserved native splash without exposing an uninitialized application.
  final VoidCallback? onInitializationFailure;

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

enum _BootstrapStatus { loading, failed, ready }

class _AppBootstrapState extends State<AppBootstrap> {
  _BootstrapStatus _status = _BootstrapStatus.loading;

  @override
  void initState() {
    super.initState();
    unawaited(_initialize());
  }

  Future<void> _initialize() async {
    try {
      await widget.initialize();
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'Expensee startup',
          context: ErrorDescription('while initializing Expensee'),
        ),
      );
      if (!mounted) return;

      setState(() => _status = _BootstrapStatus.failed);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _status == _BootstrapStatus.failed) {
          widget.onInitializationFailure?.call();
        }
      });
      return;
    }

    if (!mounted) return;
    setState(() => _status = _BootstrapStatus.ready);
  }

  void _retry() {
    setState(() => _status = _BootstrapStatus.loading);
    unawaited(_initialize());
  }

  @override
  Widget build(BuildContext context) {
    if (_status == _BootstrapStatus.ready) return widget.child;

    return MaterialApp(
      title: 'Expensee',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: _status == _BootstrapStatus.loading
          ? const StartupStatus()
          : StartupStatus(
              message: 'Unable to start Expensee. Please try again.',
              onRetry: _retry,
            ),
    );
  }
}
