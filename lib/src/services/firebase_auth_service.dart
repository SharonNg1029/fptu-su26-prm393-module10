import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'auth_service.dart';

class FirebaseAuthService {
  FirebaseAuthService({FirebaseAuth? firebaseAuth, GoogleSignIn? googleSignIn})
    : _firebaseAuth = firebaseAuth,
      _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final FirebaseAuth? _firebaseAuth;
  final GoogleSignIn _googleSignIn;
  bool _initialized = false;

  FirebaseAuth get _auth => _firebaseAuth ?? FirebaseAuth.instance;

  Stream<User?> authStateChanges() {
    return _auth.authStateChanges();
  }

  User? get currentUser => _initialized ? _auth.currentUser : null;

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    await Firebase.initializeApp();
    if (!kIsWeb) {
      await _googleSignIn.initialize();
    }
    _initialized = true;
  }

  Future<User> signInWithGoogle() async {
    await initialize();

    if (kIsWeb) {
      throw const AuthException(
        'Google Sign-In web requires the provider-rendered web button. Use Android for this demo.',
      );
    }

    if (!_googleSignIn.supportsAuthenticate()) {
      throw const AuthException(
        'Google Sign-In is not available on this platform.',
      );
    }

    final googleUser = await _googleSignIn.authenticate();
    final idToken = googleUser.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw const AuthException(
        'Google did not return an ID token. Check Firebase SHA-1/SHA-256 and Google Sign-In setup.',
      );
    }

    final credential = GoogleAuthProvider.credential(idToken: idToken);
    final result = await _auth.signInWithCredential(credential);
    final user = result.user;
    if (user == null) {
      throw const AuthException('Firebase did not return a signed-in user.');
    }
    return user;
  }

  Future<void> signOut() async {
    await initialize();
    await _auth.signOut();
    await _googleSignIn.signOut();
  }
}
