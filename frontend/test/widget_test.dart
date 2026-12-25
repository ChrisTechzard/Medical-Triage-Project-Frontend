import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_od_frontend/app.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('App starts at splash then shows onboarding', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: MyOdApp()));
    await tester.pump(); // splash frame
    expect(find.text('My OD'), findsWidgets);

    // let async load() complete (may throw MissingPluginException in tests, caught)
    await tester.pump(const Duration(milliseconds: 100));
    // advance past splash timer
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.textContaining('Care in minutes'), findsOneWidget);
  });
}
