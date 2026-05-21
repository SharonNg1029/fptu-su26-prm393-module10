import 'package:flutter/material.dart';

import '../app.dart';
import '../models/auth_session.dart';
import 'google_profile_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const routeName = '/home';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<AuthSession?>? _sessionFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sessionFuture ??= AppServices.of(context).authService.restoreSession();
  }

  Future<void> _logout() async {
    await AppServices.of(context).authService.logout();
    if (!mounted) {
      return;
    }
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(LoginScreen.routeName, (_) => false);
  }

  Future<void> _simulateTokenExpired() async {
    await AppServices.of(context).authService.expireSessionForDemo();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Session marked as expired.')));
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(LoginScreen.routeName, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Protected Home Screen'),
        actions: [
          IconButton(
            key: const Key('logout_button'),
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: FutureBuilder<AuthSession?>(
        future: _sessionFuture,
        builder: (context, snapshot) {
          final session = snapshot.data;
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          if (session == null) {
            return _EmptySession(onLogin: _logout);
          }

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                'You are logged in!',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Current token:',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              _SessionCard(session: session),
              const SizedBox(height: 16),
              _DemoTile(
                icon: Icons.key,
                title: 'Demo 10.1',
                subtitle: 'Mock backend login returns a JWT-style token.',
              ),
              _DemoTile(
                icon: Icons.cloud_done,
                title: 'Demo 10.1.R',
                subtitle: 'DummyJSON real API login with HTTP error handling.',
              ),
              _DemoTile(
                icon: Icons.person_add,
                title: 'Demo 10.2',
                subtitle: 'Validated signup form and simulated backend errors.',
              ),
              _DemoTile(
                icon: Icons.restart_alt,
                title: 'Demo 10.3',
                subtitle: 'Auto-login and logout using SharedPreferences.',
              ),
              ListTile(
                leading: const Icon(Icons.timer_off),
                title: const Text('Simulate token expired'),
                subtitle: const Text(
                  'Marks current session as expired and returns to Login.',
                ),
                onTap: _simulateTokenExpired,
              ),
              ListTile(
                leading: const Icon(Icons.g_mobiledata, size: 36),
                title: const Text('Demo 10.4'),
                subtitle: const Text(
                  'FirebaseAuth Google Sign-In and user profile.',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(
                  context,
                ).pushNamed(GoogleProfileScreen.routeName),
              ),
              _DemoTile(
                icon: Icons.notifications_active,
                title: 'Demo 10.5',
                subtitle: 'Local notification after successful login.',
              ),
            ],
          );
        },
      ),
    );
  }
}

class _EmptySession extends StatelessWidget {
  const _EmptySession({required this.onLogin});

  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_open, size: 56),
            const SizedBox(height: 16),
            const Text('No active session found.'),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onLogin,
              icon: const Icon(Icons.login),
              label: const Text('Back to login'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({required this.session});

  final AuthSession session;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Current session',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            _InfoRow(label: 'User', value: session.displayName),
            _InfoRow(label: 'Identity', value: session.emailOrUsername),
            _InfoRow(label: 'Mode', value: session.loginMode),
            _InfoRow(
              label: 'Expires',
              value: session.expiresAt.toLocal().toString(),
            ),
            const SizedBox(height: 8),
            Text('Token', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 4),
            SelectableText(session.token, key: const Key('session_token_text')),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 84,
            child: Text(label, style: Theme.of(context).textTheme.labelLarge),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class _DemoTile extends StatelessWidget {
  const _DemoTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
    );
  }
}
