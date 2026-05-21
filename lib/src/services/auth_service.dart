import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/auth_session.dart';
import '../models/signup_request.dart';
import 'session_store.dart';

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthService {
  AuthService({required SessionStore sessionStore, http.Client? client})
    : _sessionStore = sessionStore,
      _client = client ?? http.Client();

  final SessionStore _sessionStore;
  final http.Client _client;

  static const mockEmail = 'student@example.com';
  static const mockPassword = 'password123';
  static const mockToken = 'mock-token-1765086024457';

  Future<AuthSession?> loginMock(String email, String password) async {
    await Future<void>.delayed(const Duration(seconds: 2));
    if (email.trim().toLowerCase() != mockEmail || password != mockPassword) {
      return null;
    }

    final session = AuthSession(
      token: mockToken,
      displayName: 'Module 10 Demo User',
      emailOrUsername: email.trim(),
      loginMode: 'Mock backend',
      expiresAt: DateTime.now().add(const Duration(hours: 8)),
    );
    await _sessionStore.saveSession(session);
    return session;
  }

  Future<AuthSession> loginDummyJson(String username, String password) async {
    final uri = Uri.https('dummyjson.com', '/auth/login');
    final response = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username.trim(), 'password': password}),
    );

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthException(
        body['message']?.toString() ?? 'DummyJSON login failed.',
      );
    }

    final token = body['accessToken']?.toString();
    if (token == null || token.isEmpty) {
      throw const AuthException('DummyJSON did not return an access token.');
    }

    final firstName = body['firstName']?.toString() ?? '';
    final lastName = body['lastName']?.toString() ?? '';
    final displayName = '$firstName $lastName'.trim();
    final session = AuthSession(
      token: token,
      displayName: displayName.isEmpty ? username.trim() : displayName,
      emailOrUsername: body['email']?.toString() ?? username.trim(),
      loginMode: 'DummyJSON real API',
      expiresAt: DateTime.now().add(const Duration(hours: 1)),
    );
    await _sessionStore.saveSession(session);
    return session;
  }

  Future<void> signup(SignupRequest request) async {
    await Future<void>.delayed(const Duration(seconds: 1));

    final name = request.name.trim();
    if (name.length < 2) {
      throw const AuthException('Invalid name.');
    }

    final id = request.emailOrUsername.trim().toLowerCase();
    if (id.isEmpty) {
      throw const AuthException('Email or username is required.');
    }
    if (id == mockEmail || id == 'existing@test.com') {
      throw const AuthException('Email or username already exists.');
    }

    final password = request.password;
    if (password.trim() != password) {
      throw const AuthException('Password cannot start or end with spaces.');
    }
    if (password.length < 6) {
      throw const AuthException('Password is too weak.');
    }
    if (!RegExp('[A-Z]').hasMatch(password) ||
        !RegExp(r'\d').hasMatch(password)) {
      throw const AuthException(
        'Password must include 1 uppercase and 1 number.',
      );
    }
  }

  Future<AuthSession?> restoreSession() => _sessionStore.restoreSession();

  Future<void> logout() => _sessionStore.clearSession();

  Future<void> expireSessionForDemo() => _sessionStore.expireSessionNow();
}
