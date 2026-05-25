import 'package:flutter/material.dart';
import 'package:watchly_app/features/auth/data/auth_repository.dart';
import 'package:watchly_app/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:watchly_app/features/auth/presentation/screens/login_screen.dart';
import 'package:watchly_app/features/auth/presentation/screens/splash_screen.dart';
import 'package:watchly_app/features/auth/presentation/screens/signup_screen.dart';
import 'package:watchly_app/features/auth/presentation/widgets/auth_gate.dart';
import 'package:watchly_app/features/home/presentation/screens/home_screen.dart';

import 'app_routes.dart';

class AppRouter {
  const AppRouter({required this.repository});

  final AuthRepository repository;

  Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute(
          builder: (_) => SplashScreen(repository: repository),
        );
      case AppRoutes.authGate:
        return MaterialPageRoute(
          builder: (_) => AuthGate(repository: repository),
        );
      case AppRoutes.login:
        return MaterialPageRoute(
          builder: (_) => LoginScreen(repository: repository),
        );
      case AppRoutes.signup:
        return MaterialPageRoute(
          builder: (_) => SignupScreen(repository: repository),
        );
      case AppRoutes.forgotPassword:
        final initialEmail = settings.arguments is String
            ? settings.arguments as String
            : null;
        return MaterialPageRoute(
          builder: (_) => ForgotPasswordScreen(
            repository: repository,
            initialEmail: initialEmail,
          ),
        );
      case AppRoutes.home:
        final showProfileWarning = settings.arguments is bool
            ? settings.arguments as bool
            : false;
        if (repository.currentUser == null) {
          return MaterialPageRoute(
            builder: (_) => LoginScreen(repository: repository),
          );
        }
        return MaterialPageRoute(
          builder: (_) => HomeScreen(
            repository: repository,
            showProfileWarning: showProfileWarning,
          ),
        );
      default:
        return MaterialPageRoute(
          builder: (_) => SplashScreen(repository: repository),
        );
    }
  }
}
