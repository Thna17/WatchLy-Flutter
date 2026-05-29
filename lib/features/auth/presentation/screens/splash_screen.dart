import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:watchly_app/app/router/app_routes.dart';
import 'package:watchly_app/features/auth/data/auth_repository.dart';
import 'package:watchly_app/features/auth/presentation/widgets/brand_mark.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_background_layer.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_colors.dart';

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
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const Positioned.fill(child: AppBackgroundLayer()),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 160,
                  height: 200,
                  child: const Center(
                    child: BrandMark(
                      width: 200,
                      height: 150,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'WatchLy',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'DISCOVER. SAVE. WATCH.',
                  style: TextStyle(
                    color: AppColors.textLight,
                    fontSize: 16,
                    letterSpacing: 0.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 102),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: const SizedBox(
                    width: 200,
                    height: 6,
                    child: LinearProgressIndicator(
                      color: AppColors.accent,
                      backgroundColor: AppColors.surfaceSoft,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
