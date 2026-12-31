import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_od_frontend/app.dart';
import 'package:my_od_frontend/core/auth/auth_controller.dart';
import 'package:my_od_frontend/core/theme/app_colors.dart';
import 'package:my_od_frontend/mock/mock_store.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('App starts at splash then shows onboarding', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: MyOdApp()));
    await tester.pump(); // splash frame
    expect(find.text('My OD'), findsWidgets);

    // let async load() complete (may throw MissingPluginException in tests, caught)
    await tester.pump(const Duration(milliseconds: 700));
    // advance past splash timer
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.textContaining('Care in minutes'), findsOneWidget);
  });

  testWidgets('GP dashboard shows welcome note and spec-compliant bottom nav', (WidgetTester tester) async {
    final store = MockStore()..hasSeenOnboarding = true;
    expect(store.login('gp@myod.demo', 'Password123!'), isNotNull);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [mockStoreProvider.overrideWith((ref) => store)],
        child: const MyOdApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Welcome back, Dr. Ama Mensah'), findsOneWidget);
    expect(find.text('Here is your consultation overview for today.'), findsOneWidget);

    // Approved nav labels, with teal active and muted grey inactive items.
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Consultation Queue'), findsOneWidget);

    final navContext = tester.element(find.text('Dashboard'));
    final navTheme = Theme.of(navContext);
    final dashboardText = tester.widget<Text>(find.text('Dashboard'));
    expect(dashboardText.style?.color, navTheme.colorScheme.primary);
    expect(navTheme.colorScheme.primary, AppColors.primary);

    final queueText = tester.widget<Text>(find.text('Consultation Queue'));
    expect(queueText.style?.color, AppColors.onSurfaceVariant);

    // Tapping the second nav item navigates to the queue.
    await tester.tap(find.text('Consultation Queue'));
    await tester.pumpAndSettle();
    expect(find.text('Consultation queue'), findsOneWidget);
  });

  testWidgets('Returning user can replay onboarding from login', (WidgetTester tester) async {
    final store = MockStore()..hasSeenOnboarding = true;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [mockStoreProvider.overrideWith((ref) => store)],
        child: const MyOdApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Sign in'), findsWidgets);
    expect(find.text('Replay intro'), findsOneWidget);

    await tester.ensureVisible(find.text('Replay intro'));
    await tester.pump();
    await tester.tap(find.text('Replay intro'));
    await tester.pumpAndSettle();

    expect(store.hasSeenOnboarding, isFalse);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.textContaining('Connect with licensed doctors'), findsOneWidget);
  });

  testWidgets('Direct intro link shows all three exact descriptions for returning users', (WidgetTester tester) async {
    final store = MockStore()..hasSeenOnboarding = true;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [mockStoreProvider.overrideWith((ref) => store)],
        child: const MyOdApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Replay intro'), findsOneWidget);

    GoRouter.of(tester.element(find.text('Replay intro'))).go('/onboarding?intro=1');
    await tester.pumpAndSettle();

    expect(find.text('Connect with licensed doctors by video or chat in minutes — no waiting rooms, no long queues.'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Answer a few quick questions to get clear next steps and be matched with the right doctor for your symptoms.'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Receive digital prescriptions, lab requests, and same-day pharmacy delivery straight to your home.'), findsOneWidget);
  });
}
