import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:portfolio/features/app_page/models/app_model.dart';
import 'package:portfolio/features/app_page/screens/app_page.dart';
import 'package:portfolio/features/home/home.dart';
import 'package:portfolio/features/loading/initial_loading_screen.dart';
import 'package:portfolio/features/shared/project_list/project_list.dart';
import 'package:portfolio/features/projects/screens/project_list_screen.dart';
import 'package:material_ui/material_ui.dart';

Page<void> _buildRoutePage(GoRouterState state, Widget child) {
  if (kIsWeb) {
    return NoTransitionPage<void>(key: state.pageKey, child: child);
  }
  return MaterialPage<void>(key: state.pageKey, child: child);
}

GoRouter createAppRouter({String initialLocation = '/home'}) {
  return GoRouter(
    initialLocation: initialLocation,
    redirect: (context, state) {
      final path = state.uri.path;
      if (path != '/home' && path != '/') {
        InitialLoadingScreen.avoidLoadingScreen = true;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        redirect: (context, state) => '/home',
      ),
      GoRoute(
        path: '/home',
        pageBuilder: (context, state) =>
            _buildRoutePage(state, const InitialLoadingScreen(child: Home())),
        routes: [
          GoRoute(
            name: "projects",
            path: 'projects',
            pageBuilder: (context, state) =>
                _buildRoutePage(state, const ProjectListScreen()),
          ),
          GoRoute(
            name: "app",
            path: 'projects/:id',
            pageBuilder: (context, state) {
              final id = state.pathParameters['id']!;

              AppModel? app;
              for (var p in projects) {
                if (p.id == id) {
                  app = p;
                  break;
                }
              }

              if (app == null) {
                return _buildRoutePage(
                  state,
                  const Scaffold(
                    body: Center(
                      child: Text('Project not found'),
                    ),
                  ),
                );
              }

              return _buildRoutePage(
                state,
                AppPage(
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
                ),
              );
            },
          ),
        ],
      ),
    ],
  );
}

final GoRouter goRouter = createAppRouter();
