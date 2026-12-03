import 'package:portfolio/features/app_page/models/app_info.dart';
import 'package:portfolio/features/app_page/models/project_info.dart';
import 'package:portfolio/features/app_page/widgets/supported_device.dart';
import 'package:portfolio/features/app_page/models/app_button_type.dart';

enum ProjectType {
  flutter("Flutter"),
  web("Web"),
  tools("Tools"),
  aiMl("AI / ML"),
  other("Other");

  final String label;
  const ProjectType(this.label);
}

class AppModel {
  final String id;
  final String title;
  final String caption;
  final String subtitle;
  final String homeSummary;
  final String _bannerPath;
  final String _iconPath;
  final List<String> _screenshots;
  final List<String> techStack;
  final String mainTech;
  final List<ProjectType> projectTypes;
  
  // Link management params
  final String githubUrl;
  final String liveUrl;
  final AppButtonType buttonType;

  final String aboutApp;
  final List<String> features;
  final List<String> futurePlan;
  final String aboutProject;
  final List<String> challeges;
  final List<String> outcomes;
  final AppAvailability devices;
  final AppInfo appInfo;
  final ProjectInfo projectInfo;

  AppModel({
    required this.id,
    required this.title,
    required this.caption,
    required this.techStack,
    required this.mainTech,
    required this.projectTypes,
    required this._bannerPath,
    required this._iconPath,
    required this.githubUrl,
    required this.liveUrl,
    required this.buttonType,
    required this.subtitle,
    required this.homeSummary,
    required this.devices,
    required this._screenshots,
    required this.aboutApp,
    required this.features,
    required this.futurePlan,
    required this.appInfo,
    required this.aboutProject,
    required this.challeges,
    required this.outcomes,
    required this.projectInfo,
  });

  String get shareLink => "https://aswinasokan.vercel.app/home/projects/$id";

  String get bannerPath => _resolvePath(_bannerPath);
  String get iconPath => _resolvePath(_iconPath);
  List<String> get screenshots => _screenshots.map(_resolvePath).toList();

  static String _resolvePath(String path) {
    if (path.startsWith('http')) return path;
    // Pin fallback asset URLs to an immutable commit SHA rather than a mutable branch.
    const String baseUrl =
        "https://raw.githubusercontent.com/aswin-asokan/Portfolio_Flutter/ab6bfc5a276ab943abd107177973d5e27f352d47";
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;
    return "$baseUrl/$cleanPath";
  }
}
