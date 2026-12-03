import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/features/shared/widgets/toast.dart';

import '../helpers/test_app.dart';

void main() {
  setUpAll(() async {
    await loadAppFontsForTest();
  });

  group('showToast', () {
    testWidgets(
      'displays message and removes overlay after dismiss animation',
      (WidgetTester tester) async {
        await pumpTestWidget(
          tester,
          Scaffold(
            body: Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () => showToast(context, 'Link copied'),
                  child: const Text('Trigger'),
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('Trigger'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text('Link copied'), findsOneWidget);

        // 2s display timer + 500ms reverse fade.
        await tester.pump(const Duration(seconds: 2));
        await tester.pump(const Duration(milliseconds: 600));
        expect(find.text('Link copied'), findsNothing);
      },
    );

    testWidgets('safely handles unmount before 2s dismiss timer fires', (
      WidgetTester tester,
    ) async {
      await pumpTestWidget(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () => showToast(context, 'Ephemeral toast'),
                child: const Text('Trigger'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Trigger'));
      await tester.pump();
      expect(find.text('Ephemeral toast'), findsOneWidget);

      // Replace widget tree before 2s timer completes.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 3));
      expect(tester.takeException(), isNull);
    });
  });
}
