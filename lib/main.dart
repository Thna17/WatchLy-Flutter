import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'app/watchly_app.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase.initializeApp() connect flutter app to firebase project.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const WatchLyApp());
}
