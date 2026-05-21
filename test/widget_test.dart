import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:module10_auth_demo/src/app.dart';
import 'package:module10_auth_demo/src/screens/home_screen.dart';
import 'package:module10_auth_demo/src/screens/login_screen.dart';
import 'package:module10_auth_demo/src/screens/signup_screen.dart';
import 'package:module10_auth_demo/src/services/auth_service.dart';
import 'package:module10_auth_demo/src/services/firebase_auth_service.dart';
import 'package:module10_auth_demo/src/services/notification_service.dart';
import 'package:module10_auth_demo/src/services/session_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeNotificationService extends NotificationService {
  bool loginNotificationShown = false;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> showLoginSuccess() async {
    loginNotificationShown = true;
  }
}

void main() {
  late SessionStore sessionStore;
  late AuthService authService;
  late FirebaseAuthService firebaseAuthService;
  late FakeNotificationService notificationService;

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      Module10App(
        authService: authService,
        firebaseAuthService: firebaseAuthService,
        notificationService: notificationService,
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    sessionStore = SessionStore();
    authService = AuthService(sessionStore: sessionStore);
    firebaseAuthService = FirebaseAuthService();
    notificationService = FakeNotificationService();
  });

  testWidgets('login validation shows field errors', (tester) async {
    await pumpApp(tester);

    await tester.enterText(find.byKey(const Key('login_identifier_field')), '');
    await tester.enterText(find.byKey(const Key('login_password_field')), '');
    await tester.tap(find.byKey(const Key('login_button')));
    await tester.pump();

    expect(find.text('Email is required.'), findsOneWidget);
    expect(find.text('Password is required.'), findsOneWidget);
  });

  testWidgets('successful mock login saves token and opens Home', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.byKey(const Key('login_button')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text(AuthService.mockToken), findsOneWidget);
    expect(notificationService.loginNotificationShown, isTrue);
  });

  testWidgets('invalid mock login stays on Login', (tester) async {
    await pumpApp(tester);

    await tester.enterText(
      find.byKey(const Key('login_password_field')),
      'wrong-password',
    );
    await tester.tap(find.byKey(const Key('login_button')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Invalid credentials.'), findsOneWidget);
  });

  testWidgets('signup requires matching passwords', (tester) async {
    await pumpApp(tester);

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -220));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('signup_name_field')),
      'Student',
    );
    await tester.enterText(
      find.byKey(const Key('signup_email_field')),
      'student@test.com',
    );
    await tester.enterText(
      find.byKey(const Key('signup_password_field')),
      'Password1',
    );
    await tester.enterText(
      find.byKey(const Key('signup_confirm_field')),
      'Password2',
    );
    await tester.tap(find.byKey(const Key('signup_button')));
    await tester.pump();

    expect(find.byType(SignupScreen), findsOneWidget);
    expect(find.text('Passwords must match.'), findsOneWidget);
  });

  testWidgets('session restore skips Login and opens Home', (tester) async {
    SharedPreferences.setMockInitialValues({
      'auth_token': 'saved_token',
      'auth_display_name': 'Saved User',
      'auth_email_or_username': 'saved@test.com',
      'auth_login_mode': 'Mock backend',
      'auth_expires_at_epoch_ms': DateTime.now()
          .add(const Duration(hours: 2))
          .millisecondsSinceEpoch,
    });
    sessionStore = SessionStore();
    authService = AuthService(sessionStore: sessionStore);
    firebaseAuthService = FirebaseAuthService();

    await pumpApp(tester);

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('saved_token'), findsOneWidget);
  });

  testWidgets('logout clears session and returns to Login', (tester) async {
    SharedPreferences.setMockInitialValues({
      'auth_token': 'saved_token',
      'auth_display_name': 'Saved User',
      'auth_email_or_username': 'saved@test.com',
      'auth_login_mode': 'Mock backend',
      'auth_expires_at_epoch_ms': DateTime.now()
          .add(const Duration(hours: 2))
          .millisecondsSinceEpoch,
    });
    sessionStore = SessionStore();
    authService = AuthService(sessionStore: sessionStore);
    firebaseAuthService = FirebaseAuthService();

    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('logout_button')));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(await sessionStore.restoreSession(), isNull);
  });

  testWidgets('expired session returns to Login on app start', (tester) async {
    SharedPreferences.setMockInitialValues({
      'auth_token': 'expired_token',
      'auth_display_name': 'Expired User',
      'auth_email_or_username': 'expired@test.com',
      'auth_login_mode': 'Mock backend',
      'auth_expires_at_epoch_ms': DateTime.now()
          .subtract(const Duration(minutes: 1))
          .millisecondsSinceEpoch,
    });
    sessionStore = SessionStore();
    authService = AuthService(sessionStore: sessionStore);
    firebaseAuthService = FirebaseAuthService();

    await pumpApp(tester);

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(await sessionStore.restoreSession(), isNull);
  });
}
