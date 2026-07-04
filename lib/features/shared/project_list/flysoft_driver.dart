import 'package:portfolio/features/app_page/models/app_button_type.dart';
import 'package:portfolio/features/app_page/models/app_info.dart';
import 'package:portfolio/features/app_page/models/app_model.dart';
import 'package:portfolio/features/app_page/models/icon_models.dart';
import 'package:portfolio/features/app_page/models/project_enums.dart';
import 'package:portfolio/features/app_page/models/project_info.dart';
import 'package:portfolio/features/app_page/widgets/supported_device.dart';

AppModel flysoftDriver = AppModel(
  id: "flysoft_driver",
  title: "Flysoft Driver",
  caption:
      "A lightweight delivery companion that optimizes routes for faster and more efficient deliveries.",
  techStack: ["Flutter", "WebView", "Google Maps", "HERE WeGo"],
  mainTech: "• Flutter",
  projectTypes: [ProjectType.flutter, ProjectType.tools],
  bannerPath:
      "https://firebasestorage.googleapis.com/v0/b/portfolio-assets-337f2.firebasestorage.app/o/flysoft_driver%2Fflysoft_driver_banner.webp?alt=media",
  iconPath:
      "https://firebasestorage.googleapis.com/v0/b/portfolio-assets-337f2.firebasestorage.app/o/floorplan%2Finternship_logo.webp?alt=media",
  githubUrl: "",
  subtitle: "Deliver Smarter. Drive Less.",
  homeSummary:
      "Flysoft Driver simplifies delivery planning by generating optimized routes from multiple stops, allowing drivers to navigate efficiently using their preferred maps application.",
  buttonType: AppButtonType.playstore,
  liveUrl:
      "https://play.google.com/store/apps/details?id=com.flysoft.driver&hl=en_IN",
  devices: AppAvailability.phone,
  screenshots: [
    "https://firebasestorage.googleapis.com/v0/b/portfolio-assets-337f2.firebasestorage.app/o/flysoft_driver%2Fflysoft_driver1.webp?alt=media",
    "https://firebasestorage.googleapis.com/v0/b/portfolio-assets-337f2.firebasestorage.app/o/flysoft_driver%2Fflysoft_driver2.webp?alt=media",
    "https://firebasestorage.googleapis.com/v0/b/portfolio-assets-337f2.firebasestorage.app/o/flysoft_driver%2Fflysoft_driver3.webp?alt=media",
  ],

  aboutApp:
      "Flysoft Driver is a logistics application built to help delivery personnel organize deliveries more efficiently. Drivers can set their starting location manually or using GPS, add delivery stops by scanning QR codes or entering addresses manually, and generate an optimized delivery route. The app integrates seamlessly with Google Maps and HERE WeGo, allowing users to begin navigation with a single tap while minimizing unnecessary travel and improving delivery efficiency.",

  features: [
    "No Login Required:\nStart planning deliveries instantly without creating an account or completing any registration process.",
    "Flexible Start Location:\nChoose your starting point either by using your device's current GPS location or by manually entering an address.",
    "QR Code Order Scanning:\nQuickly add delivery destinations by scanning QR codes printed on restaurant bills, reducing manual data entry.",
    "Optimized Route Planning:\nAutomatically arranges all delivery stops into an efficient route to reduce travel time and unnecessary backtracking.",
    "One-Tap Navigation:\nLaunch the optimized delivery route directly in Google Maps or HERE WeGo for turn-by-turn navigation.",
    "Cross-Platform Support:\nAvailable on both Android and iOS, providing a consistent delivery experience across devices.",
  ],

  futurePlan: [
    "The project has reached end-of-life (EOL) with no future updates planned.",
  ],

  appInfo: AppInfo(
    version: "1.1.0",
    updatedOn: "7 January 2026",
    productType: "Logistics",
    size: "17 MB",
    languages: "English, German, Chinese",
    links: [
      AppInfoIconModel(
        platform: AppInfoLink.playStore,
        link:
            "https://play.google.com/store/apps/details?id=com.flysoft.driver",
      ),
      AppInfoIconModel(
        platform: AppInfoLink.appStore,
        link: "https://apps.apple.com/us/app/flysoft-driver/id6756346354",
      ),
    ],
  ),

  aboutProject:
      "Flysoft Driver was the first application I developed after joining Flysoft Systems as a Junior Flutter Developer. The existing delivery management system was already available as a web application, and my responsibility was to transform it into a polished Flutter mobile application using WebView while ensuring a native app-like experience. I worked extensively on integrating the web platform with Flutter, handling platform-specific behaviors, and preparing the application for successful publication on both the Google Play Store and Apple App Store.",

  challeges: [
    "Resolving platform-specific WebView issues, particularly on iOS",
    "Handling navigation, page loading, and session management within WebView",
    "Ensuring consistent behavior between Android and iOS",
    "Preparing the application to satisfy Play Store and App Store release requirements",
  ],

  outcomes: [
    "Learned how to build production-ready Flutter applications using WebView",
    "Gained hands-on experience debugging platform-specific iOS issues",
    "Understood the complete application publishing workflow for both Google Play Store and Apple App Store",
    "Successfully delivered my first production application as a Junior Flutter Developer at Flysoft Systems",
  ],

  projectInfo: ProjectInfo(
    techStack: [TechStack.flutter],
    tools: [Tools.git, Tools.github, Tools.androidStudio, Tools.xcode],
    skills: [
      Skills.problemSolving,
      Skills.cleanCodeAndRefactoring,
      Skills.crossPlatForm,
      Skills.continuousLearning,
    ],
  ),
);
