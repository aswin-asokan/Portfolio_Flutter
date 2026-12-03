import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/features/app_page/screens/app_page.dart';
import 'package:portfolio/features/app_page/widgets/about_app_section.dart';
import 'package:portfolio/features/app_page/widgets/about_project_section.dart';
import 'package:portfolio/features/app_page/widgets/clipboard_field.dart';
import 'package:portfolio/features/shared/project_list/evenloops.dart';

import '../helpers/mock_http.dart';
import '../helpers/test_app.dart';

Widget _buildSampleAppPage() {
  final app = evenLoopsBusiness;
  return AppPage(
    title: app.title,
    subtitle: app.subtitle,
    iconPath: app.iconPath,
    githubUrl: app.githubUrl,
    liveUrl: app.liveUrl,
    shareLink: app.shareLink,
    buttonType: app.buttonType,
    devices: app.devices,
    screenshots: app.screenshots,
    aboutApp: app.aboutApp,
    features: app.features,
    futurePlan: app.futurePlan,
    appInfo: app.appInfo,
    aboutProject: app.aboutProject,
    challeges: app.challeges,
    outcomes: app.outcomes,
    projectInfo: app.projectInfo,
  );
}

void main() {
  setUpAll(() async {
    await loadAppFontsForTest();
  });

  group('AppPage & Share dialog', () {
    testWidgets(
      'lazily renders sections and resolves AboutProjectSection metadata',
      (WidgetTester tester) async {
        resetAppTestState();
        await HttpOverrides.runWithHttpOverrides(() async {
          await pumpTestWidget(
            tester,
            _buildSampleAppPage(),
            viewport: TestViewports.desktop,
          );
          await tester.pump();

          expect(find.text(evenLoopsBusiness.title), findsOneWidget);

          await tester.scrollUntilVisible(
            find.byType(AboutAppSection),
            350,
            scrollable: find.byType(Scrollable).first,
          );
          expect(find.text('About this app'), findsOneWidget);

          await tester.scrollUntilVisible(
            find.byType(AboutProjectSection),
            350,
            scrollable: find.byType(Scrollable).first,
          );
          expect(find.text('About this project'), findsOneWidget);
          expect(find.text('Tech Stack'), findsOneWidget);
          expect(find.text('Tools & Services'), findsOneWidget);
          expect(find.text('Skills'), findsOneWidget);

          // Drain AppSsList's 3s fallback timer cleanly.
          await tester.pump(const Duration(seconds: 3));
        }, TestHttpOverrides());
      },
    );

    testWidgets(
      'Share dialog opens and closes cleanly without controller leak errors',
      (WidgetTester tester) async {
        resetAppTestState();
        await HttpOverrides.runWithHttpOverrides(() async {
          await pumpTestWidget(
            tester,
            _buildSampleAppPage(),
            viewport: TestViewports.desktop,
          );
          await tester.pump();

          await tester.tap(find.text('Share'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.byType(AlertDialog), findsOneWidget);
          expect(find.byType(ClipboardField), findsOneWidget);
          expect(find.text(evenLoopsBusiness.shareLink), findsOneWidget);

          // Dismiss dialog by tapping barrier outside AlertDialog.
          await tester.tapAt(const Offset(10, 10));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.byType(AlertDialog), findsNothing);
          await tester.pump(const Duration(seconds: 3));
        }, TestHttpOverrides());
      },
    );
  });
}
