import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/screens/checklist_screen.dart';
import 'package:rainwater_calculator/screens/guide_screen.dart';
import 'package:rainwater_calculator/screens/kit_categories_screen.dart';
import 'package:rainwater_calculator/services/checklist_store.dart';
import 'package:rainwater_calculator/services/demo_auth_service.dart';

Future<void> pumpAppPastSplash(WidgetTester tester) async {
  await tester.pumpWidget(const RainWaterApp());
  await tester.pump(const Duration(milliseconds: 2300));
  await tester.pumpAndSettle();
  if (find.byKey(const ValueKey('onboarding_skip_button')).evaluate().isNotEmpty) {
    await tester.tap(find.byKey(const ValueKey('onboarding_skip_button')));
    await tester.pumpAndSettle();
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    DemoAuthService.instance.resetForTesting();
    ChecklistStore.instance.resetForTesting();
  });

  testWidgets('Splash screen shows logo and tagline then navigates to onboarding', (tester) async {
    await tester.pumpWidget(const RainWaterApp());
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byKey(const ValueKey('splash_screen')), findsOneWidget);
    expect(find.text('ReadyBox'), findsOneWidget);
    expect(find.text('Be Prepared, Stag Safe.'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('onboarding_screen')), findsOneWidget);
    expect(find.text('Plan ahead with confidence'), findsOneWidget);
  });

  testWidgets('Onboarding advances through 3 screens with Next and Get Started', (tester) async {
    await tester.pumpWidget(const RainWaterApp());
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    expect(find.text('WELCOME TO READYBOX'), findsOneWidget);
    expect(find.text('Plan ahead with confidence'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('onboarding_next_button')));
    await tester.pumpAndSettle();
    expect(find.text('EMERGENCY KITS'), findsOneWidget);
    expect(find.text('Build and track your kits'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('onboarding_next_button')));
    await tester.pumpAndSettle();
    expect(find.text('DISASTER SAFETY'), findsOneWidget);
    expect(find.text('Know what to do in any crisis'), findsOneWidget);
    expect(find.byKey(const ValueKey('onboarding_skip_button')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('onboarding_get_started_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('login_screen')), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('Onboarding Skip button navigates directly to login', (tester) async {
    await tester.pumpWidget(const RainWaterApp());
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('onboarding_skip_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('login_screen')), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('ReadyBox login renders demo credentials and validates inputs', (tester) async {
    await pumpAppPastSplash(tester);

    expect(find.text('ReadyBox'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.byKey(const ValueKey('demo_credentials_card')), findsOneWidget);
    expect(
      find.text('${DemoAuthService.demoEmail} / ${DemoAuthService.demoPassword}'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.byKey(const ValueKey('login_submit_button')));
    await tester.tap(find.byKey(const ValueKey('login_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
  });

  testWidgets('Invalid credentials show error banner and block navigation', (tester) async {
    await pumpAppPastSplash(tester);

    await tester.enterText(
      find.byKey(const ValueKey('login_email_field')),
      'wrong@readybox.app',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login_password_field')),
      'wrongpass',
    );

    await tester.ensureVisible(find.byKey(const ValueKey('login_submit_button')));
    await tester.tap(find.byKey(const ValueKey('login_submit_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('login_error_banner')), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('Use Demo button fills credentials and navigates to dashboard', (tester) async {
    await pumpAppPastSplash(tester);

    await tester.tap(find.byKey(const ValueKey('fill_demo_credentials_button')));
    await tester.pump();

    await tester.ensureVisible(find.byKey(const ValueKey('login_submit_button')));
    await tester.tap(find.byKey(const ValueKey('login_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back, ReadyBox Demo'), findsOneWidget);
    expect(find.byKey(const ValueKey('preparedness_progress_card')), findsOneWidget);
    expect(find.text('Preparedness Progress'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
    expect(find.text('Quick Actions'), findsOneWidget);
    expect(find.text('Emergency Kit'), findsOneWidget);
    expect(find.text('Calculate Supplies'), findsOneWidget);
    expect(find.text('History Log'), findsOneWidget);
    expect(find.text('Safety Guide'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Calculate'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Guide'), findsWidgets);
  });

  testWidgets('Show/hide password toggles obscureText', (tester) async {
    await pumpAppPastSplash(tester);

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
    await pumpAppPastSplash(tester);

    await tester.ensureVisible(find.byKey(const ValueKey('forgot_password_button')));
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

  testWidgets('Login screen is responsive on mobile and desktop sizes', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    tester.view.devicePixelRatio = 1.0;

    tester.view.physicalSize = const Size(390, 844);
    await pumpAppPastSplash(tester);
    expect(find.text('Smart readiness, simplified'), findsOneWidget);

    tester.view.physicalSize = const Size(1200, 800);
    await tester.pumpWidget(const RainWaterApp());
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();
    if (find.byKey(const ValueKey('onboarding_skip_button')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const ValueKey('onboarding_skip_button')));
      await tester.pumpAndSettle();
    }
    expect(find.text('Everything organized, ready when you are.'), findsOneWidget);
  });

  testWidgets('Registration validates inputs, saves locally, and allows login', (tester) async {
    await pumpAppPastSplash(tester);

    await tester.ensureVisible(find.byKey(const ValueKey('signup_nav_button')));
    await tester.tap(find.byKey(const ValueKey('signup_nav_button')));
    await tester.pumpAndSettle();

    // Empty validation
    await tester.ensureVisible(find.byKey(const ValueKey('signup_submit_button')));
    await tester.tap(find.byKey(const ValueKey('signup_submit_button')));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your name'), findsOneWidget);
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);

    // Duplicate demo email check
    await tester.enterText(find.byKey(const ValueKey('signup_name_field')), 'Test User');
    await tester.enterText(
      find.byKey(const ValueKey('signup_email_field')),
      DemoAuthService.demoEmail,
    );
    await tester.enterText(find.byKey(const ValueKey('signup_password_field')), 'secret123');
    await tester.ensureVisible(find.byKey(const ValueKey('signup_submit_button')));
    await tester.tap(find.byKey(const ValueKey('signup_submit_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('signup_error_banner')), findsOneWidget);

    // Valid registration
    await tester.enterText(find.byKey(const ValueKey('signup_name_field')), 'Alex Rivera');
    await tester.enterText(
      find.byKey(const ValueKey('signup_email_field')),
      'alex@readybox.app',
    );
    await tester.enterText(find.byKey(const ValueKey('signup_password_field')), 'secret123');
    await tester.ensureVisible(find.byKey(const ValueKey('signup_submit_button')));
    await tester.tap(find.byKey(const ValueKey('signup_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);

    // Verify persisted in SharedPreferences and reloadable
    DemoAuthService.instance.resetForTesting();
    await DemoAuthService.instance.loadSavedAccounts();

    // Sign in with newly registered local account
    await tester.enterText(
      find.byKey(const ValueKey('login_email_field')),
      'alex@readybox.app',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login_password_field')),
      'secret123',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('login_submit_button')));
    await tester.tap(find.byKey(const ValueKey('login_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back, Alex Rivera'), findsOneWidget);
    expect(DemoAuthService.instance.currentUser?.name, 'Alex Rivera');
  });

  testWidgets('Forgot password validates email and shows demo success message', (tester) async {
    await pumpAppPastSplash(tester);

    await tester.ensureVisible(find.byKey(const ValueKey('forgot_password_button')));
    await tester.tap(find.byKey(const ValueKey('forgot_password_button')));
    await tester.pumpAndSettle();

    // Empty email validation
    await tester.tap(find.byKey(const ValueKey('forgot_submit_button')));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your email'), findsOneWidget);

    // Invalid email validation
    await tester.enterText(find.byKey(const ValueKey('forgot_email_field')), 'not-an-email');
    await tester.tap(find.byKey(const ValueKey('forgot_submit_button')));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a valid email address'), findsOneWidget);

    // Valid email shows demo success message
    await tester.enterText(
      find.byKey(const ValueKey('forgot_email_field')),
      'demo@readybox.app',
    );
    await tester.tap(find.byKey(const ValueKey('forgot_submit_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('forgot_success_card')), findsOneWidget);
    expect(find.text('Demo Reset Link Ready'), findsOneWidget);
    expect(
      find.text(
        'Demo mode: A password reset link has been simulated for demo@readybox.app.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Return to Login'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('Dashboard quick action navigates via bottom navigation', (tester) async {
    await pumpAppPastSplash(tester);

    await tester.tap(find.byKey(const ValueKey('fill_demo_credentials_button')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const ValueKey('login_submit_button')));
    await tester.tap(find.byKey(const ValueKey('login_submit_button')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('quick_action_calculate')));
    await tester.tap(find.byKey(const ValueKey('quick_action_calculate')));
    await tester.pumpAndSettle();

    final navBar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(navBar.selectedIndex, 1);
  });

  testWidgets('Kit categories screen displays all 7 emergency categories', (tester) async {
    await pumpAppPastSplash(tester);

    await tester.tap(find.byKey(const ValueKey('fill_demo_credentials_button')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const ValueKey('login_submit_button')));
    await tester.tap(find.byKey(const ValueKey('login_submit_button')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('quick_action_kit')));
    await tester.tap(find.byKey(const ValueKey('quick_action_kit')));
    await tester.pumpAndSettle();

    expect(find.text('Kit Categories'), findsOneWidget);
    final mainScrollable = find.descendant(
      of: find.byType(KitCategoriesScreen),
      matching: find.byType(Scrollable),
    ).first;

    for (final name in [
      'Food',
      'Water',
      'First Aid',
      'Documents',
      'Communication',
      'Clothing',
      'Hygiene',
    ]) {
      final finder = find.text(name);
      await tester.scrollUntilVisible(finder, 200, scrollable: mainScrollable);
      expect(finder, findsOneWidget);
    }

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('kit_category_food')),
      -200,
      scrollable: mainScrollable,
    );
    await tester.tap(find.byKey(const ValueKey('kit_category_food')));
    await tester.pumpAndSettle();

    expect(find.text('Essential Items'), findsOneWidget);
    expect(find.text('Canned beans'), findsOneWidget);
  });

  testWidgets('Emergency checklist toggles packed status and saves locally', (tester) async {
    await pumpAppPastSplash(tester);

    await tester.tap(find.byKey(const ValueKey('fill_demo_credentials_button')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const ValueKey('login_submit_button')));
    await tester.tap(find.byKey(const ValueKey('login_submit_button')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('preparedness_progress_card')));
    await tester.pumpAndSettle();

    expect(find.text('Emergency Checklist'), findsOneWidget);
    expect(find.text('0 of 12 supplies packed'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('checklist_item_water_3day')));
    await tester.pumpAndSettle();

    expect(find.text('1 of 12 supplies packed'), findsOneWidget);
    expect(find.text('Packed'), findsWidgets);

    final prefs = await SharedPreferences.getInstance();
    final savedJson = prefs.getString(ChecklistScreen.itemsStorageKey);
    expect(savedJson, isNotNull);
    expect(savedJson, contains('"id":"water_3day","title":"Bottled water (3-day supply)","category":"Water","isPacked":true'));
  });

  testWidgets('Manage kit items supports add, edit, and delete with confirmation', (tester) async {
    await pumpAppPastSplash(tester);

    await tester.tap(find.byKey(const ValueKey('fill_demo_credentials_button')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const ValueKey('login_submit_button')));
    await tester.tap(find.byKey(const ValueKey('login_submit_button')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('preparedness_progress_card')));
    await tester.pumpAndSettle();

    // Add item
    await tester.tap(find.byKey(const ValueKey('add_kit_item_fab')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('kit_item_title_field')), 'Flashlight');
    await tester.tap(find.byKey(const ValueKey('kit_item_save_button')));
    await tester.pumpAndSettle();

    expect(find.text('Flashlight'), findsOneWidget);
    expect(find.text('0 of 13 supplies packed'), findsOneWidget);

    // Edit item
    await tester.tap(find.byKey(const ValueKey('edit_item_water_3day')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('kit_item_title_field')),
      'Bottled water (5-day)',
    );
    await tester.tap(find.byKey(const ValueKey('kit_item_save_button')));
    await tester.pumpAndSettle();

    expect(find.text('Bottled water (5-day)'), findsOneWidget);

    // Delete cancel keeps item
    await tester.tap(find.byKey(const ValueKey('delete_item_water_3day')));
    await tester.pumpAndSettle();
    expect(find.text('Delete Item?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('delete_cancel_button')));
    await tester.pumpAndSettle();
    expect(find.text('Bottled water (5-day)'), findsOneWidget);

    // Delete confirm removes item
    await tester.tap(find.byKey(const ValueKey('delete_item_water_3day')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('delete_confirm_button')));
    await tester.pumpAndSettle();

    expect(find.text('Bottled water (5-day)'), findsNothing);
    expect(find.text('0 of 12 supplies packed'), findsOneWidget);
  });

  testWidgets('Progress tracker updates automatically with packed, pending, and category stats', (tester) async {
    await pumpAppPastSplash(tester);

    await tester.tap(find.byKey(const ValueKey('fill_demo_credentials_button')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const ValueKey('login_submit_button')));
    await tester.tap(find.byKey(const ValueKey('login_submit_button')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('preparedness_progress_card')));
    await tester.pumpAndSettle();

    // Pack one Water item
    await tester.tap(find.byKey(const ValueKey('checklist_item_water_3day')));
    await tester.pumpAndSettle();

    // Open Progress Tracker
    await tester.tap(find.byKey(const ValueKey('open_progress_tracker_button')));
    await tester.pumpAndSettle();

    expect(find.text('Progress Tracker'), findsOneWidget);
    expect(find.text('1'), findsOneWidget); // Packed Items
    expect(find.text('11'), findsOneWidget); // Pending Items
    expect(find.text('8%'), findsOneWidget); // 1/12 rounded
    expect(find.text('Category-wise Progress'), findsOneWidget);
    expect(find.text('Food'), findsOneWidget);
    expect(find.text('Water'), findsOneWidget);
    expect(find.text('1/2 (50%)'), findsOneWidget);
  });

  testWidgets('Disaster guides screen lists all 7 guides and opens details', (tester) async {
    await pumpAppPastSplash(tester);

    await tester.tap(find.byKey(const ValueKey('fill_demo_credentials_button')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const ValueKey('login_submit_button')));
    await tester.tap(find.byKey(const ValueKey('login_submit_button')));
    await tester.pumpAndSettle();

    // Navigate to Guide tab (index 3) via Quick Action
    await tester.ensureVisible(find.byKey(const ValueKey('quick_action_guide')));
    await tester.tap(find.byKey(const ValueKey('quick_action_guide')));
    await tester.pumpAndSettle();

    expect(find.text('Disaster Guides'), findsOneWidget);
    final guideScrollable = find.descendant(
      of: find.byType(GuideScreen),
      matching: find.byType(Scrollable),
    ).first;

    for (final name in [
      'Floods',
      'Earthquakes',
      'Cyclones',
      'Fires',
      'Landslides',
      'Thunderstorms',
      'Heatwaves',
    ]) {
      final finder = find.text(name);
      await tester.scrollUntilVisible(finder, 200, scrollable: guideScrollable);
      expect(finder, findsOneWidget);
    }

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('disaster_guide_floods')),
      -200,
      scrollable: guideScrollable,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('disaster_guide_floods')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('disaster_guide_floods')));
    await tester.pumpAndSettle();

    expect(find.text('Before'), findsOneWidget);
    expect(find.text('During'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('After'),
      200,
      scrollable: find.descendant(
        of: find.byType(DisasterGuideDetailScreen),
        matching: find.byType(Scrollable),
      ).first,
    );
    expect(find.text('After'), findsOneWidget);
  });
}
