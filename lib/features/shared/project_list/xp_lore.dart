import 'package:portfolio/features/app_page/models/app_button_type.dart';
import 'package:portfolio/features/app_page/models/app_info.dart';
import 'package:portfolio/features/app_page/models/app_model.dart';
import 'package:portfolio/features/app_page/models/icon_models.dart';
import 'package:portfolio/features/app_page/models/project_enums.dart';
import 'package:portfolio/features/app_page/models/project_info.dart';
import 'package:portfolio/features/app_page/widgets/supported_device.dart';

AppModel xpLore = AppModel(
  id: "xp_lore",
  title: "XP Lore",
  caption:
      "An AI-powered RPG-inspired tourism app that transforms travel into an adventure.",
  techStack: ["Gemini AI", "Local Storage"],
  mainTech: "• Flutter",
  projectTypes: [ProjectType.flutter, ProjectType.aiMl],
  bannerPath:
      "https://firebasestorage.googleapis.com/v0/b/portfolio-assets-337f2.firebasestorage.app/o/xp_lore%2Fxp_lore_banner.webp?alt=media",
  iconPath:
      "https://firebasestorage.googleapis.com/v0/b/portfolio-assets-337f2.firebasestorage.app/o/xp_lore%2Fxplore_icon.webp?alt=media",
  githubUrl: "https://github.com/Najiya-Nazrin/Travel-and-Toursim",
  subtitle: "Explore India. Earn XP. Unlock Adventures.",
  homeSummary:
      "XP Lore blends AI trip planning with RPG-inspired progression, making cultural exploration more engaging through quests, levels, badges, and adventure mechanics.",
  buttonType: AppButtonType.download,
  liveUrl:
      "https://github.com/Najiya-Nazrin/Travel-and-Toursim/releases/tag/0.0.1",
  devices: AppAvailability.android,
  screenshots: [
    "https://firebasestorage.googleapis.com/v0/b/portfolio-assets-337f2.firebasestorage.app/o/xp_lore%2FXP%20_Lore1.webp?alt=media",
    "https://firebasestorage.googleapis.com/v0/b/portfolio-assets-337f2.firebasestorage.app/o/xp_lore%2FXP%20_Lore2.webp?alt=media",
    "https://firebasestorage.googleapis.com/v0/b/portfolio-assets-337f2.firebasestorage.app/o/xp_lore%2FXP%20_Lore3.webp?alt=media",
    "https://firebasestorage.googleapis.com/v0/b/portfolio-assets-337f2.firebasestorage.app/o/xp_lore%2FXP%20_Lore4.webp?alt=media",
  ],
  aboutApp:
      "XP Lore is a Smart India Hackathon project designed to make tourism exciting through gamification. Instead of simply planning trips, users embark on adventures where they gain XP, level up, earn badges, manage HP and stamina, and unlock achievements while exploring India's culture, traditions, festivals, and local cuisine. The app features an AI-powered trip planner using Gemini, allowing users to generate personalized travel itineraries while encouraging cultural discovery through RPG mechanics.",

  features: [
    "AI Trip Planner:\nGenerates personalized travel itineraries using Gemini AI based on user preferences, destination, duration, and interests.",
    "RPG Progression System:\nEarn XP, level up, unlock adventure titles, and make every journey feel like progressing through a role-playing game.",
    "HP & Stamina Mechanics:\nIntroduces game-inspired health and stamina systems that encourage users to complete trips, explore destinations, and experience local cuisine.",
    "Trip Management:\nCreate, save, revisit, and continue planned trips anytime without losing your travel progress.",
    "Adventure Dashboard:\nDisplays player statistics including level, XP, HP, stamina, badges, and overall travel progress in an engaging game-like interface.",
    "Achievement & Badge System:\nRewards users with badges and titles for exploring destinations, completing adventures, and reaching milestones.",
    "Offline Progress Storage:\nStores user progression, statistics, and saved trips locally, allowing seamless access without requiring an internet connection.",
    "Culture-Centric Recommendations:\nHighlights Indian traditions, festivals, local cuisine, and regional attractions to promote meaningful cultural exploration.",
    "Gamified Tourism Experience:\nTransforms conventional trip planning into an interactive adventure, motivating users to explore through quests and progression rather than simple itineraries.",
  ],

  futurePlan: [
    "Replace Gemini with a custom AI travel model",
    "Blockchain-based travel reward system",
    "Hotel and restaurant reward partnerships",
    "Quest system and global leaderboards",
    "Cloud backup and authentication",
    "Social travel and multiplayer experiences",
  ],

  appInfo: AppInfo(
    version: "0.0.1",
    updatedOn: "30 September 2025",
    productType: "Travel & Tourism",
    size: "53 MB",
    languages: "English",
    links: [
      AppInfoIconModel(
        platform: AppInfoLink.github,
        link: "https://github.com/Najiya-Nazrin/Travel-and-Toursim",
      ),
    ],
  ),

  aboutProject:
      "XP Lore was developed as part of Smart India Hackathon 2025 to address a common challenge in tourism—keeping users engaged beyond itinerary planning. My contribution focused on researching RPG mechanics that could meaningfully improve user engagement, designing gamification concepts, integrating AI-powered trip generation using Gemini, and developing the Flutter application. Through extensive research and multiple presentations, we combined game progression with tourism to create an experience where exploring India's culture feels like completing an adventure rather than following a checklist.",

  challeges: [
    "Finding high-quality datasets covering Kerala tourist destinations and local food",
    "Prompt engineering and AI tuning for reliable trip generation",
    "Balancing RPG mechanics without making the experience overly complex",
    "Researching gamification concepts suitable for real-world tourism",
  ],

  outcomes: [
    "Learned how RPG mechanics significantly improve user engagement and retention",
    "Gained practical experience integrating Gemini into Flutter applications",
    "Improved research, presentation, and product planning skills",
    "Successfully built a functional hackathon prototype combining AI and gamification",
  ],

  projectInfo: ProjectInfo(
    techStack: [TechStack.flutter, TechStack.firebase, TechStack.geminiApi],
    tools: [Tools.git, Tools.github, Tools.figma],
    skills: [
      Skills.aiModelIntegration,
      Skills.problemSolving,
      Skills.research,
      Skills.projectManagement,
      Skills.presentationAndPitching,
      Skills.uiUxDesign,
    ],
  ),
);
