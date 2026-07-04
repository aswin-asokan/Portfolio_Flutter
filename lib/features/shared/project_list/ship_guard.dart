import 'package:portfolio/features/app_page/models/app_button_type.dart';
import 'package:portfolio/features/app_page/models/app_info.dart';
import 'package:portfolio/features/app_page/models/app_model.dart';
import 'package:portfolio/features/app_page/models/icon_models.dart';
import 'package:portfolio/features/app_page/models/project_enums.dart';
import 'package:portfolio/features/app_page/models/project_info.dart';
import 'package:portfolio/features/app_page/widgets/supported_device.dart';

AppModel shipGuard = AppModel(
  id: "shipguard",
  title: "ShipGuard",
  caption:
      "AI-powered shipment fraud detection using machine learning and anomaly detection.",
  techStack: ["React", "Firebase", "Python", "Machine Learning"],
  mainTech: "• Python",
  projectTypes: [ProjectType.web, ProjectType.aiMl],
  bannerPath:
      "https://firebasestorage.googleapis.com/v0/b/portfolio-assets-337f2.firebasestorage.app/o/ship_guard%2Fshipguard_banner.webp?alt=media",
  iconPath:
      "https://firebasestorage.googleapis.com/v0/b/portfolio-assets-337f2.firebasestorage.app/o/ship_guard%2Fshipguard_icon.webp?alt=media",
  githubUrl: "https://github.com/aswin-asokan/cognizant_hackathon",
  subtitle: "Detecting Fraud Before It Ships.",
  homeSummary:
      "ShipGuard leverages multiple machine learning models to identify suspicious shipment activities, helping logistics providers detect fraud through intelligent anomaly detection and predictive analytics.",
  buttonType: AppButtonType.github,
  liveUrl: "",
  devices: AppAvailability.codeOnly,
  screenshots: [
    "https://firebasestorage.googleapis.com/v0/b/portfolio-assets-337f2.firebasestorage.app/o/ship_guard%2Fshipguard1.webp?alt=media",
  ],

  aboutApp:
      "ShipGuard is an AI-powered shipment fraud detection platform developed to identify suspicious logistics activities before they become costly problems. The application combines multiple machine learning models—including Isolation Forest, Random Forest, LSTM Autoencoder, and GRU—to analyze shipment records, detect anomalies, and classify fraudulent behavior. A React-based dashboard enables users to upload shipment data and visualize AI-generated fraud predictions, while Firebase securely manages authentication and cloud data storage.",

  features: [
    "AI-Based Fraud Detection:\nCombines Isolation Forest, Random Forest, LSTM Autoencoder, and GRU models to detect fraudulent shipment patterns and logistics anomalies.",
    "Shipment Monitoring Dashboard:\nProvides a clean React-based interface for uploading shipment records and visualizing AI-powered fraud detection results.",
    "Synthetic Dataset Generation:\nGenerates labeled fraud samples using Isolation Forest to overcome the lack of publicly available logistics fraud datasets.",
    "Random Forest Classification:\nUses a trained Random Forest model on synthetic data to classify shipments as legitimate or potentially fraudulent.",
    "Secure User Authentication:\nImplements Firebase Authentication to ensure secure access and protect shipment records and fraud analysis results.",
    "Cloud Data Management:\nStores shipment details, user information, and AI predictions securely using Firebase Firestore for reliable access and scalability.",
    "REST API Integration:\nConnects the frontend with backend AI services through Express.js APIs, enabling seamless prediction requests and data synchronization.",
    "Real-Time Fraud Insights:\nHighlights suspicious shipments instantly, allowing users to quickly identify abnormal logistics events and investigate further.",
  ],

  futurePlan: [
    "The project has reached end-of-life (EOL) with no future updates planned.",
  ],

  appInfo: AppInfo(
    version: "-",
    updatedOn: "27 October 2025",
    productType: "Logistics & AI",
    size: "-",
    languages: "English",
    links: [
      AppInfoIconModel(
        platform: AppInfoLink.github,
        link: "https://github.com/aswin-asokan/cognizant_hackathon",
      ),
    ],
  ),

  aboutProject:
      "ShipGuard was developed to tackle one of the biggest challenges in modern logistics—shipment fraud. My primary responsibility was coordinating the frontend and backend teams to ensure seamless communication between the React application, backend APIs, Firebase services, and machine learning modules. I trained the Random Forest model using a synthetically generated fraud dataset and contributed to the project's overall integration and presentation. Due to backend integration challenges close to the final evaluation, we temporarily adopted a Streamlit-based interface to demonstrate the AI models successfully. The project was well received and eventually earned me an opportunity to join Cognizant as a GenC candidate.",

  challeges: [
    "Lack of publicly available shipment datasets containing labeled fraud cases",
    "Generating reliable synthetic fraud data for supervised model training",
    "Coordinating integration between frontend, backend, Firebase, and AI modules",
    "Backend integration issues before the final presentation required switching to Streamlit for the AI demonstration",
    "Balancing detection accuracy while minimizing false positives and false negatives",
  ],

  outcomes: [
    "Learned to train and evaluate Random Forest models for real-world fraud detection",
    "Gained practical experience creating synthetic datasets using anomaly detection techniques",
    "Strengthened frontend-backend coordination and project management skills",
    "Improved technical presentation and demonstration abilities under tight deadlines",
    "Received an opportunity to join Cognizant as a GenC candidate through the project's evaluation",
  ],

  projectInfo: ProjectInfo(
    techStack: [TechStack.react, TechStack.python, TechStack.firebase],
    tools: [Tools.git, Tools.github, Tools.vsCode],
    skills: [
      Skills.aiModelIntegration,
      Skills.problemSolving,
      Skills.projectManagement,
      Skills.presentationAndPitching,
      Skills.teamCollaboration,
      Skills.continuousLearning,
    ],
  ),
);
