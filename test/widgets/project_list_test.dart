import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/features/app_page/models/app_model.dart';
import 'package:portfolio/features/projects/screens/project_list_screen.dart';
import 'package:portfolio/features/shared/project_list/project_list.dart';

import '../helpers/mock_http.dart';
import '../helpers/test_app.dart';

void main() {
  setUpAll(() async {
    await loadAppFontsForTest();
  });

  group('ProjectListScreen', () {
    testWidgets('renders mobile 2-column grid without overflow', (
      WidgetTester tester,
    ) async {
      resetAppTestState();
      await HttpOverrides.runWithHttpOverrides(() async {
        await pumpTestWidget(
          tester,
          const ProjectListScreen(),
          viewport: TestViewports.mobile,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.text('All Projects'), findsOneWidget);
        expect(find.byType(ProjectGridCard), findsWidgets);
      }, TestHttpOverrides());
    });

    testWidgets('category filter chips update displayed projects', (
      WidgetTester tester,
    ) async {
      resetAppTestState();
      await HttpOverrides.runWithHttpOverrides(() async {
        await pumpTestWidget(
          tester,
          const ProjectListScreen(),
          viewport: TestViewports.desktop,
        );
        await tester.pump();

        // Scroll filter bar into view cleanly.
        await tester.scrollUntilVisible(
          find.text('AI / ML'),
          300,
          scrollable: find.byType(Scrollable).first,
        );

        await tester.tap(find.text('AI / ML'));
        await tester.pump();

        final aiProjects =
            projects
                .where((p) => p.projectTypes.contains(ProjectType.aiMl))
                .toList();
        expect(aiProjects, isNotEmpty);

        final firstAiTitle = aiProjects.first.title.replaceAll('Trelza ', '');
        expect(find.text(firstAiTitle), findsOneWidget);

        // Switching to All restores Flutter projects such as evenLoops Business.
        await tester.tap(find.text('All'));
        await tester.pump();
        expect(find.text('evenLoops Business'), findsOneWidget);
      }, TestHttpOverrides());
    });
  });
}
