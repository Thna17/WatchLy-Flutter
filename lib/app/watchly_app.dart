import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:watchly_app/app/router/app_router.dart';
import 'package:watchly_app/app/router/app_routes.dart';
import 'package:watchly_app/app/theme/app_theme.dart';
import 'package:watchly_app/features/auth/data/auth_repository.dart';

class WatchLyApp extends StatelessWidget {
  const WatchLyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = AuthRepository(
      auth: FirebaseAuth.instance,
      firestore: FirebaseFirestore.instance,
    );
    final router = AppRouter(repository: repository);

    return MaterialApp(
      title: 'WatchLy',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      initialRoute: AppRoutes.splash,
      onGenerateRoute: router.onGenerateRoute,
    );
  }
}
