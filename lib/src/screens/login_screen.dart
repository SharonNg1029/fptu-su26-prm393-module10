import 'package:flutter/material.dart';

import '../app.dart';
import '../models/auth_session.dart';
import '../services/auth_service.dart';
import 'home_screen.dart';
import 'signup_screen.dart';

enum LoginMode { mock, realApi }

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  static const routeName = '/login';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController(text: AuthService.mockEmail);
  final _passwordController = TextEditingController(
    text: AuthService.mockPassword,
  );
  LoginMode _mode = LoginMode.mock;
  bool _loading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _loading = true);
    try {
      final services = AppServices.of(context);
      AuthSession? session;
      if (_mode == LoginMode.mock) {
        session = await services.authService.loginMock(
          _emailController.text,
          _passwordController.text,
        );
        if (session == null) {
          _showMessage('Invalid credentials.');
          return;
        }
      } else {
        session = await services.authService.loginDummyJson(
          _emailController.text,
          _passwordController.text,
        );
      }

      await services.notificationService.showLoginSuccess();
      if (!mounted) {
        return;
      }
      Navigator.of(context).pushReplacementNamed(HomeScreen.routeName);
    } on AuthException catch (error) {
      _showMessage(error.message);
    } catch (_) {
      _showMessage('Login failed. Check your network and credentials.');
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

  String? _validateIdentifier(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return _mode == LoginMode.mock
          ? 'Email is required.'
          : 'Username is required.';
    }
    if (_mode == LoginMode.mock && !text.contains('@')) {
      return 'Email must contain @.';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if ((value ?? '').isEmpty) {
      return 'Password is required.';
    }
    if ((value ?? '').length < 6) {
      return 'Password must be at least 6 characters.';
    }
    return null;
  }

  void _setMode(LoginMode mode) {
    setState(() {
      _mode = mode;
      if (mode == LoginMode.mock) {
        _emailController.text = AuthService.mockEmail;
        _passwordController.text = AuthService.mockPassword;
      } else {
        _emailController.text = 'emilys';
        _passwordController.text = 'emilyspass';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Demo 10.1 - Backend Login')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Icon(Icons.verified_user, size: 56, color: colorScheme.primary),
                const SizedBox(height: 12),
                Text(
                  'Login',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'Demo 10.1 mock login and Demo 10.1.R real API login.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                SegmentedButton<LoginMode>(
                  segments: const [
                    ButtonSegment(
                      value: LoginMode.mock,
                      label: Text('Mock'),
                      icon: Icon(Icons.memory),
                    ),
                    ButtonSegment(
                      value: LoginMode.realApi,
                      label: Text('DummyJSON'),
                      icon: Icon(Icons.cloud_sync),
                    ),
                  ],
                  selected: {_mode},
                  onSelectionChanged: _loading
                      ? null
                      : (selection) => _setMode(selection.first),
                ),
                const SizedBox(height: 24),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        key: const Key('login_identifier_field'),
                        controller: _emailController,
                        enabled: !_loading,
                        decoration: InputDecoration(
                          labelText: _mode == LoginMode.mock
                              ? 'Email'
                              : 'Username',
                          prefixIcon: const Icon(Icons.person_outline),
                        ),
                        validator: _validateIdentifier,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        key: const Key('login_password_field'),
                        controller: _passwordController,
                        enabled: !_loading,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            tooltip: _obscurePassword
                                ? 'Show password'
                                : 'Hide password',
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                          ),
                        ),
                        validator: _validatePassword,
                      ),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        key: const Key('login_button'),
                        onPressed: _loading ? null : _login,
                        icon: _loading
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.login),
                        label: Text(_loading ? 'Signing in...' : 'Login'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: _loading
                      ? null
                      : () => Navigator.of(
                          context,
                        ).pushNamed(SignupScreen.routeName),
                  child: const Text('Create account'),
                ),
                const SizedBox(height: 16),
                const _CredentialHint(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CredentialHint extends StatelessWidget {
  const _CredentialHint();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Demo credentials',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const Text('Mock: student@example.com / password123'),
            const Text('DummyJSON: emilys / emilyspass'),
          ],
        ),
      ),
    );
  }
}
