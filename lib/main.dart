import 'package:flutter/material.dart';

import 'src/app.dart';
import 'src/services/auth_service.dart';
import 'src/services/firebase_auth_service.dart';
import 'src/services/notification_service.dart';
import 'src/services/session_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final sessionStore = SessionStore();
  final authService = AuthService(sessionStore: sessionStore);
  final firebaseAuthService = FirebaseAuthService();
  final notificationService = NotificationService();
  await notificationService.initialize();

  runApp(
    Module10App(
      authService: authService,
      firebaseAuthService: firebaseAuthService,
      notificationService: notificationService,
    ),
  );
}
