import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/themes/theme_provider.dart';
import 'package:portfolio/features/home/home.dart';
import 'package:portfolio/main.dart';
import 'package:provider/provider.dart';

import 'helpers/mock_http.dart';
import 'helpers/test_app.dart';

void main() {
  testWidgets('App finishes initial loading and renders Home', (
    WidgetTester tester,
  ) async {
    await loadAppFontsForTest();
    resetAppTestState();
    setTestViewport(tester, TestViewports.desktop);

    await HttpOverrides.runWithHttpOverrides(() async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(),
          child: const MyApp(),
        ),
      );

      // Pump through the 3 precache batches (real async codec decode),
      // the 400ms completion delay, and the 350ms AnimatedSwitcher transition.
      for (int i = 0; i < 8; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 200));
        if (find.byType(Home).evaluate().isNotEmpty) break;
      }
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(MaterialApp), findsOneWidget);
      expect(find.byType(Home), findsOneWidget);
      expect(find.text("Aswin"), findsOneWidget);
    }, TestHttpOverrides());
  });
}
