import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/themes/darkmode.dart';
import 'package:portfolio/core/themes/lightmode.dart';
import 'package:portfolio/core/themes/theme_provider.dart';
import 'package:portfolio/features/app_page/widgets/app_ss_list.dart';
import 'package:portfolio/features/loading/initial_loading_screen.dart';
import 'package:portfolio/features/pinterest/screens/pinterest_section.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TestViewports {
  static const Size mobile = Size(390, 844);
  static const Size tablet = Size(820, 1180);
  static const Size desktop = Size(1440, 900);
}

bool _fontsLoadedForTest = false;

/// Loads bundled TTF fonts into [FontLoader] so layout tests measure real
/// typography rather than Flutter's oversized Ahem fallback font.
Future<void> loadAppFontsForTest() async {
  if (_fontsLoadedForTest) return;
  _fontsLoadedForTest = true;

  const fontFiles = <String, List<String>>{
    'BalsamiqSans': [
      'assets/fonts/BalsamiqSans-Regular.ttf',
      'assets/fonts/BalsamiqSans-Bold.ttf',
      'assets/fonts/BalsamiqSans-Italic.ttf',
      'assets/fonts/BalsamiqSans-BoldItalic.ttf',
    ],
    'ComicRelief': [
      'assets/fonts/ComicRelief-Regular.ttf',
      'assets/fonts/ComicRelief-Bold.ttf',
    ],
    'PixelifySans': [
      'assets/fonts/PixelifySans-Regular.ttf',
      'assets/fonts/PixelifySans-Medium.ttf',
      'assets/fonts/PixelifySans-SemiBold.ttf',
      'assets/fonts/PixelifySans-Bold.ttf',
    ],
  };

  for (final entry in fontFiles.entries) {
    final loader = FontLoader(entry.key);
    for (final path in entry.value) {
      loader.addFont(rootBundle.load(path));
    }
    await loader.load();
  }
}

/// Resets global static caches and SharedPreferences between tests.
void resetAppTestState({Map<String, Object> initialPrefs = const {}}) {
  TestWidgetsFlutterBinding.ensureInitialized();
  const MethodChannel pathProviderChannel = MethodChannel(
    'plugins.flutter.io/path_provider',
  );
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(pathProviderChannel, (MethodCall call) async {
        if (call.method == 'getTemporaryDirectory' ||
            call.method == 'getApplicationSupportDirectory' ||
            call.method == 'getApplicationDocumentsDirectory') {
          return Directory.systemTemp.path;
        }
        return null;
      });

  SharedPreferences.setMockInitialValues(initialPrefs);
  InitialLoadingScreen.avoidLoadingScreen = false;
  PinterestSection.resetCacheForTest();
  AppSsList.clearCacheForTest();
}

/// Configures the test window size and registers automatic teardown reset.
void setTestViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

/// Pumps an isolated screen/widget inside a themed [MaterialApp] with
/// [ThemeProvider].
Future<void> pumpTestWidget(
  WidgetTester tester,
  Widget child, {
  Size viewport = TestViewports.desktop,
  ThemeMode themeMode = ThemeMode.light,
}) async {
  setTestViewport(tester, viewport);
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: MaterialApp(
        theme: lightmode,
        darkTheme: darkmode,
        themeMode: themeMode,
        home: child,
      ),
    ),
  );
}
