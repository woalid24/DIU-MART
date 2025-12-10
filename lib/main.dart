import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'core/app_theme.dart';
import 'services/auth_service.dart';
import 'services/database_service.dart';

// Placeholder for screens - we will implement these next
import 'features/auth/login_screen.dart';
import 'features/market/home_screen.dart';

import 'services/hive_service.dart'; // Added

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // -- Local First Setup --
  await HiveService.initHive(); // Initialize Hive
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const DiuMartApp());
}

class DiuMartApp extends StatelessWidget {
  const DiuMartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        Provider(create: (_) => DatabaseService()),
        Provider(create: (_) => HiveService()), // Added HiveService
      ],
      child: MaterialApp(
        title: 'DIU Mart',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    
    // Simple state checking
    if (authService.isAuthenticated) {
      return const HomeScreen();
    } else {
      return const LoginScreen();
    }
  }
}
