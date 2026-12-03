import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/features/shared/utils/url_launcher_helper.dart';
import 'package:url_launcher/url_launcher.dart';

import '../helpers/test_app.dart';

void main() {
  setUpAll(() async {
    await loadAppFontsForTest();
  });

  group('parseSafeExternalUri', () {
    test('allows https and http with host and rejects unsafe schemes', () {
      expect(
        parseSafeExternalUri('https://aswinasokan.vercel.app/home'),
        isNotNull,
      );
      expect(parseSafeExternalUri('  http://example.com/test  '), isNotNull);

      expect(parseSafeExternalUri(''), isNull);
      expect(parseSafeExternalUri('javascript:alert(1)'), isNull);
      expect(parseSafeExternalUri('data:text/html,<svg/>'), isNull);
      expect(parseSafeExternalUri('file:///etc/passwd'), isNull);
      expect(parseSafeExternalUri('https://'), isNull);
      expect(parseSafeExternalUri('mailto:test@example.com'), isNull);
    });

    test('allows mailto only when allowMailto is true and address or query is non-empty', () {
      expect(
        parseSafeExternalUri('mailto:test@example.com', allowMailto: true),
        isNotNull,
      );
      expect(
        parseSafeExternalUri(
          'mailto:?subject=Hello&body=https%3A%2F%2Fexample.com',
          allowMailto: true,
        ),
        isNotNull,
      );
      expect(parseSafeExternalUri('mailto:', allowMailto: true), isNull);
      expect(parseSafeExternalUri('mailto:?', allowMailto: true), isNull);
    });
  });

  group('launchExternalUrl', () {
    testWidgets(
      'shows failure toast for unsafe URL without invoking launcher',
      (WidgetTester tester) async {
        bool invoked = false;
        bool? result;

        await pumpTestWidget(
          tester,
          Scaffold(
            body: Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () async {
                    result = await launchExternalUrl(
                      context,
                      'javascript:alert(1)',
                      failureMessage: 'Blocked unsafe URL',
                      canLaunchFn: (_) async {
                        invoked = true;
                        return true;
                      },
                    );
                  },
                  child: const Text('Open'),
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(invoked, isFalse);
        expect(result, isFalse);
        expect(find.text('Blocked unsafe URL'), findsOneWidget);

        await tester.pump(const Duration(seconds: 2));
        await tester.pump(const Duration(milliseconds: 600));
      },
    );

    testWidgets('shows failure toast when canLaunch returns false or throws', (
      WidgetTester tester,
    ) async {
      bool shouldThrow = false;
      bool? result;

      await pumpTestWidget(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () async {
                  result = await launchExternalUrl(
                    context,
                    'https://example.com',
                    failureMessage: 'Launch failed',
                    canLaunchFn: (_) async {
                      if (shouldThrow) throw StateError('boom');
                      return false;
                    },
                  );
                },
                child: const Text('Open'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(result, isFalse);
      expect(find.text('Launch failed'), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Launch failed'), findsNothing);

      shouldThrow = true;
      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(result, isFalse);
      expect(find.text('Launch failed'), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Launch failed'), findsNothing);
    });

    testWidgets('invokes launcher and returns true on valid URL', (
      WidgetTester tester,
    ) async {
      Uri? launchedUri;
      LaunchMode? launchedMode;
      bool? result;

      await pumpTestWidget(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () async {
                  result = await launchExternalUrl(
                    context,
                    'https://example.com/docs',
                    mode: LaunchMode.externalApplication,
                    canLaunchFn: (_) async => true,
                    launchFn: (uri, {mode = LaunchMode.platformDefault}) async {
                      launchedUri = uri;
                      launchedMode = mode;
                      return true;
                    },
                  );
                },
                child: const Text('Open'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pump();

      expect(result, isTrue);
      expect(launchedUri, Uri.parse('https://example.com/docs'));
      expect(launchedMode, LaunchMode.externalApplication);
      expect(find.text('Could not open link'), findsNothing);
    });
  });
}
