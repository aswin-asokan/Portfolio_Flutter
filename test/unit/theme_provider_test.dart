import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/themes/theme_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ThemeProvider', () {
    test('loads persisted dark preference from SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({'theme_preference': 'dark'});
      final provider = ThemeProvider();

      // Let async _loadTheme() microtask/future settle.
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(provider.themeMode, ThemeMode.dark);
      expect(provider.isDarkMode, isTrue);
      expect(provider.isSwitchingTheme, isFalse);
    });

    testWidgets('toggleTheme flips mode, toggles overlay state, and persists', (
      WidgetTester tester,
    ) async {
      SharedPreferences.setMockInitialValues({'theme_preference': 'light'});
      final provider = ThemeProvider();
      await tester.pump();

      late BuildContext capturedContext;
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: provider,
          child: MaterialApp(
            themeMode: provider.themeMode,
            theme: ThemeData.light(),
            darkTheme: ThemeData.dark(),
            home: Builder(
              builder: (context) {
                capturedContext = context;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      expect(provider.themeMode, ThemeMode.light);

      final toggleFuture = provider.toggleTheme(capturedContext);
      expect(provider.isSwitchingTheme, isTrue);

      await tester.pump(const Duration(milliseconds: 300));
      expect(provider.themeMode, ThemeMode.dark);

      await tester.pump(const Duration(milliseconds: 600));
      await toggleFuture;
      expect(provider.isSwitchingTheme, isFalse);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('theme_preference'), 'dark');
    });
  });
}
