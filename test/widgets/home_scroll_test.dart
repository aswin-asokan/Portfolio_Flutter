import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/features/contact/screens/contact_me.dart';
import 'package:portfolio/features/education/screens/education.dart';
import 'package:portfolio/features/footer/screens/footer.dart';
import 'package:portfolio/features/home/home.dart';
import 'package:portfolio/features/pinterest/screens/pinterest_section.dart';

import '../helpers/mock_http.dart';
import '../helpers/test_app.dart';

void main() {
  setUpAll(() async {
    await loadAppFontsForTest();
  });

  group('Home responsive layout & lazy scrolling', () {
    for (final entry in <String, Size>{
      'mobile': TestViewports.mobile,
      'tablet': TestViewports.tablet,
      'desktop': TestViewports.desktop,
    }.entries) {
      testWidgets('renders and scrolls to bottom without overflow on ${entry.key}', (
        WidgetTester tester,
      ) async {
        resetAppTestState();
        await HttpOverrides.runWithHttpOverrides(() async {
          await pumpTestWidget(
            tester,
            const Home(),
            viewport: entry.value,
          );
          await tester.pump();

          final scrollFinder = find.byType(CustomScrollView);
          expect(scrollFinder, findsOneWidget);
          final verticalScrollable =
              find
                  .descendant(
                    of: scrollFinder,
                    matching: find.byType(Scrollable),
                  )
                  .first;

          // Scroll progressively down until Footer is visible.
          await tester.scrollUntilVisible(
            find.byType(Education),
            400,
            scrollable: verticalScrollable,
          );
          expect(find.byType(Education), findsOneWidget);

          await tester.scrollUntilVisible(
            find.byType(Footer),
            400,
            scrollable: verticalScrollable,
          );
          expect(find.byType(PinterestSection), findsOneWidget);
          expect(find.byType(ContactMe), findsOneWidget);
          expect(find.byType(Footer), findsOneWidget);

          await tester.pump(const Duration(milliseconds: 200));
        }, TestHttpOverrides());
      });
    }

    testWidgets('Navbar Contact tap scrolls from top to ContactMe across unbuilt slivers', (
      WidgetTester tester,
    ) async {
      resetAppTestState();
      await HttpOverrides.runWithHttpOverrides(() async {
        await pumpTestWidget(
          tester,
          const Home(),
          viewport: TestViewports.desktop,
        );
        await tester.pump();

        expect(find.byType(ContactMe), findsNothing);

        await tester.tap(find.text('Contact'));
        for (int i = 0; i < 15; i++) {
          await tester.pump(const Duration(milliseconds: 150));
          if (find.byType(ContactMe).evaluate().isNotEmpty) break;
        }
        await tester.pump(const Duration(milliseconds: 600));

        expect(find.byType(ContactMe), findsOneWidget);
      }, TestHttpOverrides());
    });
  });
}
