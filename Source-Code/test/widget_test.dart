import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/app.dart';

void main() {
  testWidgets('ReadyBox login renders and validates inputs', (tester) async {
    await tester.pumpWidget(const RainWaterApp());

    expect(find.text('ReadyBox'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.byKey(const ValueKey('login_email_field')), findsOneWidget);
    expect(find.byKey(const ValueKey('login_password_field')), findsOneWidget);
    expect(find.byKey(const ValueKey('forgot_password_button')), findsOneWidget);
    expect(find.byKey(const ValueKey('signup_nav_button')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('login_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
  });

  testWidgets('Show/hide password toggles obscureText', (tester) async {
    await tester.pumpWidget(const RainWaterApp());

    EditableText passwordEditable() => tester.widget<EditableText>(
          find.descendant(
            of: find.byKey(const ValueKey('login_password_field')),
            matching: find.byType(EditableText),
          ),
        );

    expect(passwordEditable().obscureText, isTrue);

    await tester.tap(find.byKey(const ValueKey('toggle_password_visibility')));
    await tester.pump();
    expect(passwordEditable().obscureText, isFalse);

    await tester.tap(find.byKey(const ValueKey('toggle_password_visibility')));
    await tester.pump();
    expect(passwordEditable().obscureText, isTrue);
  });

  testWidgets('Forgot password and sign up navigation work', (tester) async {
    await tester.pumpWidget(const RainWaterApp());

    await tester.tap(find.byKey(const ValueKey('forgot_password_button')));
    await tester.pumpAndSettle();
    expect(find.text('Forgot your password?'), findsOneWidget);

    await tester.tap(find.text('Back to Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('signup_nav_button')));
    await tester.tap(find.byKey(const ValueKey('signup_nav_button')));
    await tester.pumpAndSettle();
    expect(find.text('Join ReadyBox'), findsOneWidget);

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('Valid login navigates to app shell', (tester) async {
    await tester.pumpWidget(const RainWaterApp());

    await tester.enterText(
      find.byKey(const ValueKey('login_email_field')),
      'alex@readybox.app',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login_password_field')),
      'secret123',
    );

    await tester.tap(find.byKey(const ValueKey('login_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Calculate'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
  });

  testWidgets('Login screen is responsive on mobile and desktop sizes', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    tester.view.devicePixelRatio = 1.0;

    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpWidget(const RainWaterApp());
    await tester.pumpAndSettle();
    expect(find.text('Smart readiness, simplified'), findsOneWidget);

    tester.view.physicalSize = const Size(1200, 800);
    await tester.pumpWidget(const RainWaterApp());
    await tester.pumpAndSettle();
    expect(find.text('Everything organized, ready when you are.'), findsOneWidget);
  });
}
