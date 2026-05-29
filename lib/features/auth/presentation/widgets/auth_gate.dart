import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:watchly_app/features/auth/presentation/widgets/brand_mark.dart';

import '../../data/auth_repository.dart';
import '../screens/login_screen.dart';
import '../../../home/presentation/screens/home_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key, required this.repository});

  final AuthRepository repository;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: repository.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _AuthGateLoadingScreen();
        }

        if (snapshot.data == null) {
          return LoginScreen(repository: repository);
        }

        return HomeScreen(repository: repository);
      },
    );
  }
}

class _AuthGateLoadingScreen extends StatelessWidget {
  const _AuthGateLoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0B0D13), Color(0xFF131720), Color(0xFF0A0C12)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 72,
                  height: 52,
                  child: FittedBox(child: BrandMark(width: 200, height: 150)),
                ),
                SizedBox(height: 20),
                CircularProgressIndicator(strokeWidth: 2.6),
                SizedBox(height: 16),
                Text(
                  'Loading your account...',
                  style: TextStyle(
                    color: Color(0xFF99A2B2),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
