import 'package:flutter/material.dart';
import '../../services/auth_service.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({
    super.key,
    required this.email,
    required this.onVerified,
  });

  final String email;
  final VoidCallback onVerified;

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  final _authService = AuthService();
  bool _checking = false;
  bool _resending = false;
  String? _message;

  Future<void> _checkVerified() async {
    setState(() {
      _checking = true;
      _message = null;
    });
    try {
      final verified = await _authService.reloadAndCheckVerified();
      if (verified) {
        widget.onVerified();
      } else {
        setState(() {
          _message = 'Email not verified yet. Please click the link in your inbox.';
        });
      }
    } catch (e) {
      setState(() => _message = 'Could not check verification: $e');
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _resend() async {
    setState(() {
      _resending = true;
      _message = null;
    });
    try {
      await _authService.sendEmailVerification();
      setState(() {
        _message = 'Verification email sent to ${widget.email}.';
      });
    } catch (e) {
      setState(() => _message = 'Could not resend email: $e');
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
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
                        Icons.mark_email_unread_outlined,
                        size: 56,
                        color: scheme.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Verify Your Email',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'We sent a verification link to:\n${widget.email}',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                      if (_message != null) ...[
                        const SizedBox(height: 16),
                        Text(
                          _message!,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: scheme.primary),
                        ),
                      ],
                      const SizedBox(height: 22),
                      FilledButton(
                        onPressed: _checking ? null : _checkVerified,
                        child: _checking
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.black,
                                ),
                              )
                            : const Text("I've Verified — Continue"),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: _resending ? null : _resend,
                        child: Text(
                          _resending ? 'Sending...' : 'Resend Verification Email',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: () => _authService.signOut(),
                        child: const Text('Sign Out'),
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
