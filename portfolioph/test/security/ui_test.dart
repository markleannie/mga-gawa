import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:portfolioph/presentation/providers/auth_provider.dart';
import 'package:portfolioph/presentation/providers/theme_provider.dart';
import 'package:portfolioph/presentation/screens/auth/login_screen.dart';
import 'package:portfolioph/presentation/screens/auth/register_screen.dart';
import 'package:portfolioph/presentation/widgets/account_security_dialogs.dart';
import 'package:portfolioph/core/theme/app_theme.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });
  for (final dark in [false, true]) {
    for (final size in [const Size(360, 640), const Size(412, 915)]) {
      testWidgets(
        'login and registration fit $size in ${dark ? 'dark' : 'light'} theme',
        (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final auth = AuthProvider(), theme = ThemeProvider();
          Widget app(Widget page) => MultiProvider(
            providers: [
              ChangeNotifierProvider<AuthProvider>.value(value: auth),
              ChangeNotifierProvider<ThemeProvider>.value(value: theme),
            ],
            child: MaterialApp(
              theme: dark ? AppTheme.dark : AppTheme.light,
              home: page,
            ),
          );
          await tester.pumpWidget(app(const LoginScreen()));
          await tester.pump();
          expect(tester.takeException(), isNull);
          await tester.ensureVisible(find.text('Forgot password?'));
          await tester.tap(find.text('Forgot password?'));
          await tester.pumpAndSettle();
          expect(find.byType(RecoveryDialog), findsOneWidget);
          expect(find.text('Recovery token'), findsOneWidget);
          expect(tester.takeException(), isNull);
          await tester.tap(find.text('Close'));
          await tester.pumpAndSettle();
          await tester.pumpWidget(app(const RegisterScreen()));
          await tester.pump();
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
          auth.dispose();
          theme.dispose();
        },
      );
    }
  }
  testWidgets(
    'recovery validates password confirmation before any network request',
    (tester) async {
      final auth = AuthProvider();
      await tester.pumpWidget(
        ChangeNotifierProvider<AuthProvider>.value(
          value: auth,
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => const RecoveryDialog(),
                  ),
                  child: const Text('Recover'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Recover'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset password'));
      await tester.pump();
      expect(
        find.text('Use at least 8 characters and match the confirmation.'),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox());
      auth.dispose();
    },
  );
}
