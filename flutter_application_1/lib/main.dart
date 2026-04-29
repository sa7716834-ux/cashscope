import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cashscope/screen/login.dart';
import 'package:cashscope/screen/dashboard.dart';
import 'firebase_options.dart';

Future<void> main() async {
  // 1. Bridges the gap between Flutter and the native host (Android)
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Starts Firebase using the configuration generated for your D: drive setup
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 3. Launches the UI
  runApp(const CashscopeApp());
}

class CashscopeApp extends StatelessWidget {
  const CashscopeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cashscope PKR Detection',
      debugShowCheckedModeBanner: false,
      
      // Modern Material 3 styling
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.light,
        ),
        // This makes your app bars and buttons consistent
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
      ),

      // ── Reactive auth-state routing ──────────────────────────────────
      // StreamBuilder listens to FirebaseAuth.authStateChanges().
      // • User signed in  → DashboardScreen
      // • User signed out → LoginScreen
      // This solves the "app doesn't redirect after login/signup" bug.
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // 1. While Firebase is still determining auth state, show a splash
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          // 2. User is authenticated → go to Dashboard
          if (snapshot.hasData) {
            return const DashboardScreen();
          }

          // 3. User is NOT authenticated → show Login
          return const LoginScreen();
        },
      ),
    );
  }
}