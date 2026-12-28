import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'models/app_user.dart';
import 'screens/admin/admin_shell.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/auth/owner_status_screen.dart';
import 'screens/auth/verify_email_screen.dart';
import 'screens/owner/owner_shell.dart';
import 'screens/staff/staff_shell.dart';
import 'screens/tenant/tenant_shell.dart';
import 'services/auth_service.dart';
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
  void _refreshAuth() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PG Management',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.dark,
      home: widget.firebaseReady
          ? StreamBuilder<User?>(
              stream: FirebaseAuth.instance.authStateChanges(),
              builder: (context, authSnap) {
                if (authSnap.connectionState == ConnectionState.waiting) {
                  return const _LoadingScaffold();
                }

                final user = authSnap.data;
                if (user == null) {
                  return AuthScreen(
                    firebaseReady: widget.firebaseReady,
                    initError: widget.initError,
                  );
                }

                if (!user.emailVerified) {
                  return VerifyEmailScreen(
                    email: user.email ?? '',
                    onVerified: _refreshAuth,
                  );
                }

                return _RoleRouter(uid: user.uid);
              },
            )
          : AuthScreen(
              firebaseReady: false,
              initError: widget.initError,
            ),
    );
  }
}

class _RoleRouter extends StatelessWidget {
  const _RoleRouter({required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();

    return StreamBuilder<AppUser?>(
      stream: authService.watchUserProfile(uid),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const _LoadingScaffold();
        }
        if (snap.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Could not load profile: ${snap.error}'),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () => authService.signOut(),
                      child: const Text('Sign Out'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final appUser = snap.data;
        if (appUser == null) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Account profile not found.'),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () => authService.signOut(),
                      child: const Text('Sign Out'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        switch (appUser.role) {
          case UserRole.admin:
            if (appUser.status != AccountStatus.approved) {
              return OwnerStatusScreen(appUser: appUser);
            }
            return AdminShell(adminUser: appUser);
          case UserRole.owner:
            if (appUser.status != AccountStatus.approved) {
              return OwnerStatusScreen(appUser: appUser);
            }
            return OwnerShell(appUser: appUser);
          case UserRole.staff:
            if (appUser.status != AccountStatus.approved) {
              return OwnerStatusScreen(appUser: appUser);
            }
            return StaffShell(appUser: appUser);
          case UserRole.tenant:
            if (appUser.status != AccountStatus.approved) {
              return OwnerStatusScreen(appUser: appUser);
            }
            return TenantShell(appUser: appUser);
        }
      },
    );
  }
}

class _LoadingScaffold extends StatelessWidget {
  const _LoadingScaffold();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
