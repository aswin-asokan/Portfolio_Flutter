import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/features/app_page/models/app_model.dart';
import 'package:portfolio/features/shared/project_list/evenloops.dart';
import 'package:portfolio/features/shared/project_list/featured_projects.dart';
import 'package:portfolio/features/shared/project_list/project_list.dart';

void main() {
  group('Project catalog integrity', () {
    test('contains expected project counts with unique non-empty IDs', () {
      expect(projects.length, 18);
      expect(featuredProjects.length, 8);

      final ids = projects.map((p) => p.id).toList();
      expect(ids.every((id) => id.trim().isNotEmpty), isTrue);
      expect(ids.toSet().length, ids.length);

      for (final featured in featuredProjects) {
        expect(ids.contains(featured.id), isTrue);
      }
    });

    test('all project media URLs and shareLinks are valid HTTPS URIs', () {
      for (final project in projects) {
        expect(project.title.trim(), isNotEmpty);
        expect(project.homeSummary.trim(), isNotEmpty);
        expect(project.projectTypes, isNotEmpty);

        final shareUri = Uri.tryParse(project.shareLink);
        expect(shareUri?.scheme, 'https');
        expect(shareUri?.path, '/home/projects/${project.id}');

        for (final url in [
          project.bannerPath,
          project.iconPath,
          ...project.screenshots,
        ]) {
          final uri = Uri.tryParse(url);
          expect(uri, isNotNull, reason: 'Invalid URL "$url" in ${project.id}');
          expect(uri!.scheme, 'https', reason: 'Expected HTTPS for "$url"');
          expect(uri.hasAuthority, isTrue);
        }
      }
    });

    test('AppModel relative path resolution pins to immutable commit SHA', () {
      final sample = AppModel(
        id: 'sample_app',
        title: 'Sample',
        caption: 'Caption',
        techStack: const ['Flutter'],
        mainTech: '• Flutter',
        projectTypes: evenLoopsBusiness.projectTypes,
        bannerPath: '/assets/banner.webp',
        iconPath: 'assets/icon.webp',
        githubUrl: '',
        liveUrl: '',
        buttonType: evenLoopsBusiness.buttonType,
        subtitle: 'Subtitle',
        homeSummary: 'Summary',
        devices: evenLoopsBusiness.devices,
        screenshots: const ['/assets/s1.webp'],
        aboutApp: 'About',
        features: const [],
        futurePlan: const [],
        appInfo: evenLoopsBusiness.appInfo,
        aboutProject: 'About project',
        challeges: const [],
        outcomes: const [],
        projectInfo: evenLoopsBusiness.projectInfo,
      );

      expect(
        sample.bannerPath,
        'https://raw.githubusercontent.com/aswin-asokan/Portfolio_Flutter/ab6bfc5a276ab943abd107177973d5e27f352d47/assets/banner.webp',
      );
      expect(
        sample.iconPath,
        'https://raw.githubusercontent.com/aswin-asokan/Portfolio_Flutter/ab6bfc5a276ab943abd107177973d5e27f352d47/assets/icon.webp',
      );
      expect(sample.bannerPath.contains('/dev/'), isFalse);
      expect(sample.screenshots.single.endsWith('/assets/s1.webp'), isTrue);
    });
  });
}
