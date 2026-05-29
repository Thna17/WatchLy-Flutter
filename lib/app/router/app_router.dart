import 'package:flutter/material.dart';
import 'package:watchly_app/features/auth/data/auth_repository.dart';
import 'package:watchly_app/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:watchly_app/features/auth/presentation/screens/login_screen.dart';
import 'package:watchly_app/features/auth/presentation/screens/splash_screen.dart';
import 'package:watchly_app/features/auth/presentation/screens/signup_screen.dart';
import 'package:watchly_app/features/auth/presentation/widgets/auth_gate.dart';
import 'package:watchly_app/features/details/presentation/screens/movie_details_screen.dart';
import 'package:watchly_app/features/home/presentation/screens/home_screen.dart';
import 'package:watchly_app/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:watchly_app/features/profile/presentation/screens/account_settings_screen.dart';
import 'package:watchly_app/features/profile/presentation/screens/notification_settings_screen.dart';
import 'package:watchly_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:watchly_app/features/search/presentation/screens/search_screen.dart';
import 'package:watchly_app/features/trailer/presentation/screens/trailer_player_screen.dart';
import 'package:watchly_app/features/watchlist/presentation/screens/add_note_screen.dart';
import 'package:watchly_app/features/watchlist/presentation/screens/watchlist_screen.dart';

import 'app_routes.dart';

class AppRouter {
  const AppRouter({required this.repository});

  final AuthRepository repository;

  Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return _buildRoute(
          settings: settings,
          builder: (_) => SplashScreen(repository: repository),
        );
      case AppRoutes.authGate:
        return _buildRoute(
          settings: settings,
          builder: (_) => AuthGate(repository: repository),
        );
      case AppRoutes.login:
        return _buildRoute(
          settings: settings,
          builder: (_) => LoginScreen(repository: repository),
        );
      case AppRoutes.signup:
        return _buildRoute(
          settings: settings,
          builder: (_) => SignupScreen(repository: repository),
        );
      case AppRoutes.forgotPassword:
        final initialEmail = settings.arguments is String
            ? settings.arguments as String
            : null;
        return _buildRoute(
          settings: settings,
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
          return _buildRoute(
            settings: settings,
            builder: (_) => LoginScreen(repository: repository),
          );
        }
        return _buildRoute(
          settings: settings,
          builder: (_) => HomeScreen(
            repository: repository,
            showProfileWarning: showProfileWarning,
          ),
        );
      case AppRoutes.search:
        if (repository.currentUser == null) {
          return _buildRoute(
            settings: settings,
            builder: (_) => LoginScreen(repository: repository),
          );
        }
        final initialQuery = settings.arguments is String
            ? settings.arguments as String
            : null;
        return _buildRoute(
          settings: settings,
          builder: (_) =>
              SearchScreen(repository: repository, initialQuery: initialQuery),
        );
      case AppRoutes.watchlist:
        if (repository.currentUser == null) {
          return _buildRoute(
            settings: settings,
            builder: (_) => LoginScreen(repository: repository),
          );
        }
        return _buildRoute(
          settings: settings,
          builder: (_) => WatchlistScreen(repository: repository),
        );
      case AppRoutes.profile:
        if (repository.currentUser == null) {
          return _buildRoute(
            settings: settings,
            builder: (_) => LoginScreen(repository: repository),
          );
        }
        return _buildRoute(
          settings: settings,
          builder: (_) => ProfileScreen(repository: repository),
        );
      case AppRoutes.notifications:
        if (repository.currentUser == null) {
          return _buildRoute(
            settings: settings,
            builder: (_) => LoginScreen(repository: repository),
          );
        }
        return _buildRoute(
          settings: settings,
          builder: (_) => const NotificationsScreen(),
        );
      case AppRoutes.accountSettings:
        if (repository.currentUser == null) {
          return _buildRoute(
            settings: settings,
            builder: (_) => LoginScreen(repository: repository),
          );
        }
        return _buildRoute(
          settings: settings,
          builder: (_) => const AccountSettingsScreen(),
        );
      case AppRoutes.notificationSettings:
        if (repository.currentUser == null) {
          return _buildRoute(
            settings: settings,
            builder: (_) => LoginScreen(repository: repository),
          );
        }
        return _buildRoute(
          settings: settings,
          builder: (_) => const NotificationSettingsScreen(),
        );
      case AppRoutes.movieDetails:
        if (repository.currentUser == null) {
          return _buildRoute(
            settings: settings,
            builder: (_) => LoginScreen(repository: repository),
          );
        }
        final movieId = settings.arguments is int
            ? settings.arguments as int
            : null;
        if (movieId == null) {
          return _buildRoute(
            settings: settings,
            builder: (_) => HomeScreen(repository: repository),
          );
        }
        return _buildRoute(
          settings: settings,
          builder: (_) => MovieDetailsScreen(movieId: movieId),
        );
      case AppRoutes.trailerPlayer:
        if (repository.currentUser == null) {
          return _buildRoute(
            settings: settings,
            builder: (_) => LoginScreen(repository: repository),
          );
        }
        final args = settings.arguments is TrailerPlayerScreenArgs
            ? settings.arguments as TrailerPlayerScreenArgs
            : null;
        if (args == null) {
          return _buildRoute(
            settings: settings,
            builder: (_) => HomeScreen(repository: repository),
          );
        }
        return _buildRoute(
          settings: settings,
          builder: (_) => TrailerPlayerScreen(args: args),
        );
      case AppRoutes.addNote:
        if (repository.currentUser == null) {
          return _buildRoute(
            settings: settings,
            builder: (_) => LoginScreen(repository: repository),
          );
        }
        final args = settings.arguments is AddNoteScreenArgs
            ? settings.arguments as AddNoteScreenArgs
            : null;
        if (args == null) {
          return _buildRoute(
            settings: settings,
            builder: (_) => WatchlistScreen(repository: repository),
          );
        }
        return _buildRoute(
          settings: settings,
          builder: (_) => AddNoteScreen(args: args),
        );
      default:
        return _buildRoute(
          settings: settings,
          builder: (_) => SplashScreen(repository: repository),
        );
    }
  }

  Route<dynamic> _buildRoute({
    required RouteSettings settings,
    required WidgetBuilder builder,
  }) {
    return PageRouteBuilder<void>(
      settings: settings,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      pageBuilder: (context, animation, secondaryAnimation) => builder(context),
    );
  }
}
