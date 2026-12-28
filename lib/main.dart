import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/shell/app_shell.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  bool firebaseReady = false;
  String? initError;

  if (DefaultFirebaseOptions.isConfigured) {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      firebaseReady = true;
    } catch (e) {
      initError = 'Firebase initialization failed: $e';
    }
  }

  runApp(
    PgManagementApp(
      firebaseReady: firebaseReady,
      initError: initError,
    ),
  );
}

class PgManagementApp extends StatefulWidget {
  const PgManagementApp({
    super.key,
    required this.firebaseReady,
    this.initError,
  });

  final bool firebaseReady;
  final String? initError;

  @override
  State<PgManagementApp> createState() => _PgManagementAppState();
}

class _PgManagementAppState extends State<PgManagementApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _setThemeMode(ThemeMode mode) {
    setState(() => _themeMode = mode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PG Management SaaS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _themeMode,
      home: widget.firebaseReady
          ? StreamBuilder<User?>(
              stream: FirebaseAuth.instance.authStateChanges(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }
                final user = snapshot.data;
                if (user == null) {
                  return AuthScreen(
                    firebaseReady: widget.firebaseReady,
                    initError: widget.initError,
                  );
                }
                return AppShell(
                  user: user,
                  themeMode: _themeMode,
                  onChangeThemeMode: _setThemeMode,
                );
              },
            )
          : AuthScreen(
              firebaseReady: false,
              initError: widget.initError,
            ),
    );
  }
}
