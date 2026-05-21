import 'package:flutter/material.dart';

import 'screens/google_profile_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/splash_screen.dart';
import 'services/auth_service.dart';
import 'services/firebase_auth_service.dart';
import 'services/notification_service.dart';

class Module10App extends StatelessWidget {
  const Module10App({
    required this.authService,
    required this.firebaseAuthService,
    required this.notificationService,
    super.key,
  });

  final AuthService authService;
  final FirebaseAuthService firebaseAuthService;
  final NotificationService notificationService;

  @override
  Widget build(BuildContext context) {
    return AppServices(
      authService: authService,
      firebaseAuthService: firebaseAuthService,
      notificationService: notificationService,
      child: MaterialApp(
        title: 'Module 10 Auth Demo',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xff2563eb),
            brightness: Brightness.light,
          ),
          inputDecorationTheme: const InputDecorationTheme(
            border: OutlineInputBorder(),
          ),
          useMaterial3: true,
        ),
        initialRoute: SplashScreen.routeName,
        routes: {
          SplashScreen.routeName: (_) => const SplashScreen(),
          LoginScreen.routeName: (_) => const LoginScreen(),
          SignupScreen.routeName: (_) => const SignupScreen(),
          HomeScreen.routeName: (_) => const HomeScreen(),
          GoogleProfileScreen.routeName: (_) => const GoogleProfileScreen(),
        },
      ),
    );
  }
}

class AppServices extends InheritedWidget {
  const AppServices({
    required this.authService,
    required this.firebaseAuthService,
    required this.notificationService,
    required super.child,
    super.key,
  });

  final AuthService authService;
  final FirebaseAuthService firebaseAuthService;
  final NotificationService notificationService;

  static AppServices of(BuildContext context) {
    final services = context.dependOnInheritedWidgetOfExactType<AppServices>();
    assert(services != null, 'AppServices was not found in the widget tree.');
    return services!;
  }

  @override
  bool updateShouldNotify(AppServices oldWidget) {
    return authService != oldWidget.authService ||
        firebaseAuthService != oldWidget.firebaseAuthService ||
        notificationService != oldWidget.notificationService;
  }
}
