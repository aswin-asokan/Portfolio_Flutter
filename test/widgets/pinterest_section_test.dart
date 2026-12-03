import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/features/pinterest/screens/pinterest_section.dart';

import '../helpers/mock_http.dart';
import '../helpers/test_app.dart';

void main() {
  setUpAll(() async {
    await loadAppFontsForTest();
  });

  group('PinterestSection', () {
    testWidgets('shows Feed Loading placeholder then renders ArtMyDay pins', (
      WidgetTester tester,
    ) async {
      resetAppTestState();
      final http = TestHttpOverrides(
        onRequest: (uri) {
          if (uri.path.contains('/api/pinterest')) {
            return MockHttpStub.json([
              {
                'title': 'Botanical Sketch',
                'link': 'https://www.pinterest.com/pin/123/',
                'imageUrl': 'https://i.pinimg.com/564x/sketch.png',
                'pubDate': '2026-01-01',
              },
            ]);
          }
          return MockHttpStub.png();
        },
      );

      await HttpOverrides.runWithHttpOverrides(() async {
        await pumpTestWidget(
          tester,
          const Scaffold(
            body: SingleChildScrollView(child: PinterestSection()),
          ),
          viewport: TestViewports.mobile,
        );

        // Initially shows placeholder while JSON + image preload are pending.
        expect(find.text('Feed Loading'), findsOneWidget);

        // Let real async Dio + image codec decode complete, then pump switcher.
        for (int i = 0; i < 30; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await tester.pump(const Duration(milliseconds: 250));
          if (find.text('ArtMyDay').evaluate().isNotEmpty) break;
        }
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('ArtMyDay'), findsOneWidget);
        expect(find.text('Feed Loading'), findsNothing);

        // Drain flutter_cache_manager's 10s CacheStore._scheduleCleanup timer.
        await tester.pump(const Duration(seconds: 11));
      }, http);
    });

    testWidgets('shows error state on HTTP failure and retries cleanly', (
      WidgetTester tester,
    ) async {
      resetAppTestState();
      bool shouldFail = true;
      int apiCalls = 0;
      final http = TestHttpOverrides(
        onRequest: (uri) {
          if (uri.path.contains('/api/pinterest')) {
            apiCalls++;
            if (shouldFail) {
              return MockHttpStub.json({'error': 'upstream'}, statusCode: 500);
            }
            return MockHttpStub.json([
              {
                'title': 'Recovered Pin',
                'link': 'https://www.pinterest.com/pin/456/',
                'imageUrl': 'https://i.pinimg.com/564x/recovered.png',
                'pubDate': '2026-01-02',
              },
            ]);
          }
          return MockHttpStub.png();
        },
      );

      await HttpOverrides.runWithHttpOverrides(() async {
        await pumpTestWidget(
          tester,
          const Scaffold(
            body: SingleChildScrollView(child: PinterestSection()),
          ),
          viewport: TestViewports.mobile,
        );

        for (int i = 0; i < 6; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 40)),
          );
          await tester.pump(const Duration(milliseconds: 100));
          if (find.text('Failed to load pins').evaluate().isNotEmpty) break;
        }
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Failed to load pins'), findsOneWidget);
        expect(find.text('Retry'), findsOneWidget);
        expect(apiCalls, 1);

        shouldFail = false;
        await tester.tap(find.text('Retry'));
        await tester.pump();

        for (int i = 0; i < 30; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await tester.pump(const Duration(milliseconds: 250));
          if (find.text('ArtMyDay').evaluate().isNotEmpty) break;
        }
        await tester.pump(const Duration(milliseconds: 300));

        expect(apiCalls, 2);
        expect(find.text('ArtMyDay'), findsOneWidget);

        // Drain flutter_cache_manager's 10s CacheStore._scheduleCleanup timer.
        await tester.pump(const Duration(seconds: 11));
      }, http);
    });
  });
}
