import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../app.dart';
import '../services/auth_service.dart';
import '../widgets/google_sign_in_button.dart';

class GoogleProfileScreen extends StatefulWidget {
  const GoogleProfileScreen({super.key});

  static const routeName = '/google-profile';

  @override
  State<GoogleProfileScreen> createState() => _GoogleProfileScreenState();
}

class _GoogleProfileScreenState extends State<GoogleProfileScreen> {
  Future<void>? _initFuture;
  bool _loading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _initFuture ??= AppServices.of(context).firebaseAuthService.initialize();
  }

  Future<void> _signIn() async {
    final services = AppServices.of(context);
    setState(() => _loading = true);
    try {
      await services.firebaseAuthService.signInWithGoogle();
      await services.notificationService.showLoginSuccess();
    } on AuthException catch (error) {
      _showMessage(error.message);
    } catch (error) {
      _showMessage('Google Sign-In failed: $error');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _signOut() async {
    final firebaseAuthService = AppServices.of(context).firebaseAuthService;
    setState(() => _loading = true);
    try {
      await firebaseAuthService.signOut();
    } catch (error) {
      _showMessage('Sign out failed: $error');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Firebase Google Sign-In')),
      body: FutureBuilder<void>(
        future: _initFuture,
        builder: (context, initSnapshot) {
          if (initSnapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          if (initSnapshot.hasError) {
            return _FirebaseSetupError(error: initSnapshot.error.toString());
          }

          return StreamBuilder<User?>(
            stream: AppServices.of(
              context,
            ).firebaseAuthService.authStateChanges(),
            initialData: AppServices.of(
              context,
            ).firebaseAuthService.currentUser,
            builder: (context, snapshot) {
              final user = snapshot.data;
              return ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Icon(
                    Icons.g_mobiledata,
                    size: 72,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  Text(
                    'Demo 10.4',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'FirebaseAuth + Google Sign-In',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  if (user == null)
                    GoogleSignInButton(onPressed: _signIn, loading: _loading)
                  else
                    _GoogleProfileCard(
                      user: user,
                      loading: _loading,
                      onSignOut: _signOut,
                    ),
                  const SizedBox(height: 24),
                  const _FirebaseChecklist(),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _GoogleProfileCard extends StatelessWidget {
  const _GoogleProfileCard({
    required this.user,
    required this.loading,
    required this.onSignOut,
  });

  final User user;
  final bool loading;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundImage: user.photoURL == null
                      ? null
                      : NetworkImage(user.photoURL!),
                  child: user.photoURL == null
                      ? const Icon(Icons.person)
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.displayName ?? 'Google user',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(user.email ?? 'No email returned'),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _ProfileRow(label: 'Firebase UID', value: user.uid),
            _ProfileRow(
              label: 'Email verified',
              value: user.emailVerified ? 'Yes' : 'No',
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: loading ? null : onSignOut,
              icon: loading
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.logout),
              label: Text(loading ? 'Signing out...' : 'Logout Firebase'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelLarge),
          SelectableText(value),
        ],
      ),
    );
  }
}

class _FirebaseChecklist extends StatelessWidget {
  const _FirebaseChecklist();

  @override
  Widget build(BuildContext context) {
    const items = [
      'Android package: com.example.lab10_full',
      'google-services.json in android/app/',
      'SHA-1 and SHA-256 added in Firebase Console',
      'Google Sign-In provider enabled',
      'firebase_core, firebase_auth, google_sign_in installed',
    ];

    return ExpansionTile(
      title: const Text('Firebase configuration checklist'),
      children: [
        for (final item in items)
          CheckboxListTile(
            value: true,
            onChanged: null,
            title: Text(item),
            controlAffinity: ListTileControlAffinity.leading,
          ),
      ],
    );
  }
}

class _FirebaseSetupError extends StatelessWidget {
  const _FirebaseSetupError({required this.error});

  final String error;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 56),
            const SizedBox(height: 16),
            Text(
              'Firebase is not ready',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            SelectableText(error, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
