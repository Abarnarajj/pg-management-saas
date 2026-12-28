import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../services/auth_service.dart';

class OwnerStatusScreen extends StatelessWidget {
  const OwnerStatusScreen({
    super.key,
    required this.appUser,
  });

  final AppUser appUser;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isBlocked = appUser.status == AccountStatus.blocked;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(
                        isBlocked
                            ? Icons.block_rounded
                            : Icons.hourglass_top_rounded,
                        size: 56,
                        color: isBlocked ? scheme.error : scheme.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        isBlocked
                            ? 'Account Blocked'
                            : 'Waiting for Admin Approval',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        isBlocked
                            ? 'Your owner account (${appUser.email}) has been blocked by the administrator.'
                            : 'Your PG Owner account (${appUser.email}) is verified and pending admin approval. You will get access automatically once approved.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 24),
                      OutlinedButton.icon(
                        onPressed: () => AuthService().signOut(),
                        icon: const Icon(Icons.logout),
                        label: const Text('Sign Out'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
