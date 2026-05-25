import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:watchly_app/app/router/app_routes.dart';
import 'package:watchly_app/features/auth/data/auth_repository.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.repository});

  final AuthRepository repository;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const _minimumSplashDuration = Duration(seconds: 3);

  @override
  void initState() {
    super.initState();
    unawaited(_bootstrap());
  }

  Future<void> _bootstrap() async {
    try {
      final authCheck = _resolveInitialUser();

      await Future.wait<Object?>([
        Future<void>.delayed(_minimumSplashDuration),
        authCheck,
      ]);

      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(AppRoutes.authGate);
    } catch (_) {
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(AppRoutes.authGate);
    }
  }

  Future<User?> _resolveInitialUser() async {
    final currentUser = widget.repository.currentUser;
    if (currentUser != null) {
      return currentUser;
    }

    return widget.repository.authStateChanges().first.timeout(
      const Duration(seconds: 8),
      onTimeout: () => null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF0B0D13),
      body: SizedBox.expand(
        child: ColoredBox(
          color: Color(0xFF0B0D13),
          child: Image(
            image: AssetImage('assets/images/splash_screen.png'),
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
