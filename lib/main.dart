import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'data/firebase_seeder.dart';
import 'screens/login_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    if (kIsWeb) {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: 'AIzaSyB7_W1qD9wQwqfZX78EmwtYyrECxXIRnK4',
          appId: '1:1073177817063:web:db7284b1bc9222407b5742',
          messagingSenderId: '1073177817063',
          projectId: 'makeuptestswe2040xa',
          storageBucket: 'makeuptestswe2040xa.firebasestorage.app',
        ),
      );
    } else {
      await Firebase.initializeApp();
    }
    await seedFirestoreIfNeeded();
  } catch (e) {
    debugPrint('Firebase initialization / seeding error: $e');
  }
  runApp(const PacemakerHubApp());
}

class PacemakerHubApp extends StatelessWidget {
  const PacemakerHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pacemaker Hub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const LoginScreen(),
    );
  }
}
