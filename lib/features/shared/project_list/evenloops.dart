import 'package:portfolio/features/app_page/models/app_button_type.dart';
import 'package:portfolio/features/app_page/models/app_info.dart';
import 'package:portfolio/features/app_page/models/app_model.dart';
import 'package:portfolio/features/app_page/models/icon_models.dart';
import 'package:portfolio/features/app_page/models/project_enums.dart';
import 'package:portfolio/features/app_page/models/project_info.dart';
import 'package:portfolio/features/app_page/widgets/supported_device.dart';

AppModel evenLoopsBusiness = AppModel(
  id: "evenloops_business",
  title: "evenLoops Business",
  caption:
      "An all-in-one business management platform for event vendors and catering professionals.",
  techStack: ["Flutter", "GraphQL", "Firebase"],
  mainTech: "• Flutter",
  projectTypes: [ProjectType.flutter],
  bannerPath:
      "https://firebasestorage.googleapis.com/v0/b/portfolio-assets-337f2.firebasestorage.app/o/evenloops%2Fevenloops_banner.webp?alt=media",
  iconPath:
      "https://firebasestorage.googleapis.com/v0/b/portfolio-assets-337f2.firebasestorage.app/o/evenloops%2Fevenloops_logo.webp?alt=media",
  githubUrl: "",
  subtitle: "Manage Events. Grow Your Business.",
  homeSummary:
      "evenLoops Business streamlines event management by bringing orders, packages, calendars, payments, and customer management into a single, easy-to-use application for event vendors.",
  buttonType: AppButtonType.playstore,
  liveUrl:
      "https://play.google.com/store/apps/details?id=com.evenloops.business",
  devices: AppAvailability.android,
  screenshots: [
    "https://firebasestorage.googleapis.com/v0/b/portfolio-assets-337f2.firebasestorage.app/o/evenloops%2Fevenloops1.webp?alt=media",
    "https://firebasestorage.googleapis.com/v0/b/portfolio-assets-337f2.firebasestorage.app/o/evenloops%2Fevenloops2.webp?alt=media",
    "https://firebasestorage.googleapis.com/v0/b/portfolio-assets-337f2.firebasestorage.app/o/evenloops%2Fevenloops3.webp?alt=media",
    "https://firebasestorage.googleapis.com/v0/b/portfolio-assets-337f2.firebasestorage.app/o/evenloops%2Fevenloops4.webp?alt=media",
  ],

  aboutApp:
      "evenLoops Business is a comprehensive business management application designed for catering services and event vendors. From handling customer orders and customizable event packages to tracking earnings and managing business availability, the app centralizes every essential workflow. It provides a clean dashboard, integrated calendar, payment tracking, and package sharing capabilities, enabling vendors to efficiently manage weddings, corporate events, parties, and other bookings from a single platform.",

  features: [
    "Business Dashboard:\nMonitor business performance through earnings, upcoming orders, available packages, and marked holidays from a centralized dashboard.",
    "Order Management:\nCreate, update, delete, and manage customer orders while tracking payments and contacting customers directly from the app.",
    "Package Management:\nCreate reusable event packages, edit existing ones, duplicate popular packages, share package details, and instantly create events from selected packages.",
    "Smart Calendar:\nView all scheduled events and holidays in a single calendar, mark unavailable dates, and create new bookings directly from selected dates.",
    "Customer Communication:\nQuickly reach customers through direct phone calls, simplifying order confirmations and event coordination.",
    "Account Management:\nManage business profile information, monitor subscription status, and keep account details up to date.",
    "Business Workflow Optimization:\nReduces repetitive administrative tasks by organizing orders, packages, schedules, and customer information into one efficient workflow.",
  ],

  futurePlan: [
    "Customer-facing mobile application for booking services",
    "Continuous feature improvements driven by vendor feedback",
    "Advanced analytics and business insights",
    "Online payment gateway integration",
    "Multi-vendor collaboration and staff management",
  ],

  appInfo: AppInfo(
    version: "1.0.0",
    updatedOn: "8 Junw 2026",
    productType: "Business Management",
    size: "26 MB",
    languages: "English",
    links: [
      AppInfoIconModel(
        platform: AppInfoLink.playStore,
        link:
            "https://play.google.com/store/apps/details?id=com.evenloops.business",
      ),
    ],
  ),

  aboutProject:
      "evenLoops Business is the largest professional Flutter application I have developed independently. I was responsible for building the complete Flutter application from the ground up, integrating GraphQL APIs, implementing every business workflow, and managing application builds and repository structure throughout development. While implementing the application, I also proposed several UI and UX improvements to make common vendor operations more efficient rather than strictly following the initial designs. The project gave me extensive experience building a scalable production application while working closely with backend developers to deliver a polished business solution.",

  challeges: [
    "Initial UI designs did not always align with backend database responses, requiring redesign and workflow adjustments",
    "Building and maintaining the complete Flutter application independently",
    "Handling complex business logic involving orders, packages, payments, and calendars",
    "Ensuring smooth GraphQL integration while backend APIs evolved during development",
    "Maintaining a scalable project architecture as new business features were introduced",
  ],

  outcomes: [
    "Successfully delivered a production-ready Flutter application independently",
    "Strengthened expertise in GraphQL integration and state management",
    "Improved application usability by optimizing several business workflows",
    "Gained experience managing production builds and repository organization",
    "Developed a deeper understanding of designing scalable enterprise applications",
  ],

  projectInfo: ProjectInfo(
    techStack: [TechStack.flutter, TechStack.graphql],
    tools: [
      Tools.git,
      Tools.github,
      Tools.androidStudio,
      Tools.figma,
      Tools.dbeaver,
      Tools.docker,
      Tools.npm,
    ],
    skills: [
      Skills.problemSolving,
      Skills.projectManagement,
      Skills.teamCollaboration,
    ],
  ),
);
