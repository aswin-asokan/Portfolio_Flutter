import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/themes/darkmode.dart';
import 'package:portfolio/core/themes/lightmode.dart';
import 'package:portfolio/core/themes/theme_provider.dart';
import 'package:portfolio/features/app_page/screens/app_page.dart';
import 'package:portfolio/features/home/home.dart';
import 'package:portfolio/features/loading/initial_loading_screen.dart';
import 'package:portfolio/features/projects/screens/project_list_screen.dart';
import 'package:portfolio/features/shared/extension/router.dart';
import 'package:provider/provider.dart';

import '../helpers/mock_http.dart';
import '../helpers/test_app.dart';

Future<GoRouter> _pumpRouterApp(
  WidgetTester tester, {
  String initialLocation = '/home',
}) async {
  resetAppTestState();
  if (initialLocation == '/home') {
    InitialLoadingScreen.avoidLoadingScreen = true;
  }
  setTestViewport(tester, TestViewports.desktop);

  final router = createAppRouter(initialLocation: initialLocation);
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: MaterialApp.router(
        theme: lightmode,
        darkTheme: darkmode,
        routerConfig: router,
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  return router;
}

void main() {
  setUpAll(() async {
    await loadAppFontsForTest();
  });

  group('GoRouter navigation', () {
    testWidgets(
      'Home -> AppPage via go does not synthesize ProjectListScreen and pops straight to Home',
      (WidgetTester tester) async {
        await HttpOverrides.runWithHttpOverrides(() async {
          final router = await _pumpRouterApp(tester);
          expect(find.byType(Home), findsOneWidget);

          router.go('/home/projects/evenloops_business');
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));

          expect(find.byType(AppPage), findsOneWidget);
          expect(find.byType(ProjectListScreen), findsNothing);

          // Tap Navbar back button on AppPage.
          await tester.tap(
            find.descendant(
              of: find.byType(AppPage),
              matching: find.byIcon(Icons.arrow_back_ios_new_outlined),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
          await tester.pump();

          expect(find.byType(Home), findsOneWidget);
          expect(find.byType(AppPage), findsNothing);
          expect(find.byType(ProjectListScreen), findsNothing);

          // Allow AppSsList's 3s fallback timer to clear cleanly.
          await tester.pump(const Duration(seconds: 3));
          await tester.pump();
        }, TestHttpOverrides());
      },
    );

    testWidgets(
      'Home -> ProjectListScreen -> AppPage via push returns to ProjectListScreen on back',
      (WidgetTester tester) async {
        await HttpOverrides.runWithHttpOverrides(() async {
          final router = await _pumpRouterApp(tester);

          router.go('/home/projects');
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
          expect(find.byType(ProjectListScreen), findsOneWidget);

          router.push('/home/projects/evenloops_business');
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
          expect(find.byType(AppPage), findsOneWidget);

          await tester.tap(
            find.descendant(
              of: find.byType(AppPage),
              matching: find.byIcon(Icons.arrow_back_ios_new_outlined),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
          await tester.pump();
          expect(find.byType(ProjectListScreen), findsOneWidget);
          expect(find.byType(AppPage), findsNothing);

          await tester.tap(
            find.descendant(
              of: find.byType(ProjectListScreen),
              matching: find.byIcon(Icons.arrow_back_ios_new_outlined),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
          await tester.pump();
          expect(find.byType(Home), findsOneWidget);

          await tester.pump(const Duration(seconds: 3));
        }, TestHttpOverrides());
      },
    );

    testWidgets('unknown project ID renders Project not found fallback', (
      WidgetTester tester,
    ) async {
      await HttpOverrides.runWithHttpOverrides(() async {
        await _pumpRouterApp(
          tester,
          initialLocation: '/home/projects/does_not_exist',
        );
        expect(find.text('Project not found'), findsOneWidget);
      }, TestHttpOverrides());
    });

    testWidgets(
      'deep link outside /home sets InitialLoadingScreen.avoidLoadingScreen',
      (WidgetTester tester) async {
        await HttpOverrides.runWithHttpOverrides(() async {
          await _pumpRouterApp(tester, initialLocation: '/home/projects');
          expect(InitialLoadingScreen.avoidLoadingScreen, isTrue);
          expect(find.byType(ProjectListScreen), findsOneWidget);
        }, TestHttpOverrides());
      },
    );
  });
}
