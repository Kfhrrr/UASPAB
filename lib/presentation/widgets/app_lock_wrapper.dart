import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/services/biometric_service.dart';
import '../providers/auth_provider.dart';

class AppLockWrapper extends StatefulWidget {
  final Widget child;

  const AppLockWrapper({super.key, required this.child});

  @override
  State<AppLockWrapper> createState() => _AppLockWrapperState();
}

class _AppLockWrapperState extends State<AppLockWrapper>
    with WidgetsBindingObserver {
  DateTime? _backgroundTime;

  bool _isAuthenticating = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    /// APP MASUK BACKGROUND
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _backgroundTime = DateTime.now();
    }

    /// APP DIBUKA LAGI
    if (state == AppLifecycleState.resumed) {
      /// hindari double trigger
      if (_isAuthenticating) return;

      final last = _backgroundTime;

      if (last == null) return;

      final diff = DateTime.now().difference(last);

      /// lebih dari 2 menit
      if (diff.inSeconds >= 120) {
        _isAuthenticating = true;

        try {
          /// kasih delay biar Android settle
          await Future.delayed(const Duration(milliseconds: 500));

          final ok = await BiometricService.authenticate();

          /// fingerprint gagal
          if (!ok && mounted) {
            await context.read<AuthProvider>().signOut();
          }
        } catch (e) {
          debugPrint('BIOMETRIC ERROR: $e');
        } finally {
          _isAuthenticating = false;
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
