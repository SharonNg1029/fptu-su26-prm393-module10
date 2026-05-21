import 'package:shared_preferences/shared_preferences.dart';

import '../models/auth_session.dart';

class SessionStore {
  static const _tokenKey = 'auth_token';
  static const _displayNameKey = 'auth_display_name';
  static const _emailOrUsernameKey = 'auth_email_or_username';
  static const _loginModeKey = 'auth_login_mode';
  static const _expiresAtKey = 'auth_expires_at_epoch_ms';

  Future<void> saveSession(AuthSession session) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, session.token);
    await prefs.setString(_displayNameKey, session.displayName);
    await prefs.setString(_emailOrUsernameKey, session.emailOrUsername);
    await prefs.setString(_loginModeKey, session.loginMode);
    await prefs.setInt(_expiresAtKey, session.expiresAt.millisecondsSinceEpoch);
  }

  Future<AuthSession?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    if (token == null || token.isEmpty) {
      return null;
    }
    final expiresAtEpoch = prefs.getInt(_expiresAtKey);
    if (expiresAtEpoch == null) {
      await clearSession();
      return null;
    }
    final expiresAt = DateTime.fromMillisecondsSinceEpoch(expiresAtEpoch);
    if (!expiresAt.isAfter(DateTime.now())) {
      await clearSession();
      return null;
    }

    return AuthSession(
      token: token,
      displayName: prefs.getString(_displayNameKey) ?? 'Demo user',
      emailOrUsername: prefs.getString(_emailOrUsernameKey) ?? 'unknown',
      loginMode: prefs.getString(_loginModeKey) ?? 'Restored session',
      expiresAt: expiresAt,
    );
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_displayNameKey);
    await prefs.remove(_emailOrUsernameKey);
    await prefs.remove(_loginModeKey);
    await prefs.remove(_expiresAtKey);
  }

  Future<void> expireSessionNow() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
      _expiresAtKey,
      DateTime.now()
          .subtract(const Duration(seconds: 1))
          .millisecondsSinceEpoch,
    );
  }
}
