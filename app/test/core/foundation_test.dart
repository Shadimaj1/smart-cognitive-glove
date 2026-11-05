import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_cognitive_glove/core/app_mode/data_source_mode.dart';
import 'package:smart_cognitive_glove/core/providers/locale_provider.dart';
import 'package:smart_cognitive_glove/core/providers/theme_provider.dart';
import 'package:smart_cognitive_glove/core/router/app_routes.dart';
import 'package:smart_cognitive_glove/shared/widgets/app/responsive_grid.dart';

Future<ProviderContainer> makeContainer(
    [Map<String, Object> prefsValues = const {}]) async {
  SharedPreferences.setMockInitialValues(prefsValues);
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ThemeModeController', () {
    test('defaults to dark', () async {
      final container = await makeContainer();
      expect(container.read(themeModeProvider), ThemeMode.dark);
    });

    test('restores and persists the selection', () async {
      final container =
          await makeContainer({ThemeModeController.storageKey: 'light'});
      expect(container.read(themeModeProvider), ThemeMode.light);

      await container
          .read(themeModeProvider.notifier)
          .setThemeMode(ThemeMode.system);
      expect(container.read(themeModeProvider), ThemeMode.system);
      expect(
        container
            .read(sharedPreferencesProvider)
            .getString(ThemeModeController.storageKey),
        'system',
      );
    });

    test('ignores unknown stored values', () async {
      final container =
          await makeContainer({ThemeModeController.storageKey: 'neon'});
      expect(container.read(themeModeProvider), ThemeMode.dark);
    });
  });

  group('AppLocale (riverpod_generator)', () {
    test('defaults to English and persists changes', () async {
      final container = await makeContainer();
      expect(container.read(appLocaleProvider), const Locale('en'));

      await container
          .read(appLocaleProvider.notifier)
          .setLocaleFromLanguageCode('fr');
      expect(container.read(appLocaleProvider), const Locale('fr'));
      expect(
        container
            .read(sharedPreferencesProvider)
            .getString(AppLocale.storageKey),
        'fr',
      );
    });

    test('falls back to English for unsupported stored locale', () async {
      final container = await makeContainer({AppLocale.storageKey: 'de'});
      expect(container.read(appLocaleProvider), const Locale('en'));
    });
  });

  group('DataSourceMode', () {
    test('starts in simulation mode', () async {
      final container = await makeContainer();
      expect(container.read(dataSourceModeProvider), DataSourceMode.simulation);
      expect(container.read(dataSourceModeProvider).isSimulated, isTrue);
    });

    test('refuses hardware mode while no transport exists', () async {
      final container = await makeContainer();
      final accepted = container
          .read(dataSourceModeProvider.notifier)
          .select(DataSourceMode.hardware);
      expect(accepted, isFalse);
      expect(container.read(dataSourceModeProvider), DataSourceMode.simulation);
    });

    test('allows hardware mode once a transport is available', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        hardwareTransportAvailableProvider.overrideWithValue(true),
      ]);
      addTearDown(container.dispose);

      expect(
        container
            .read(dataSourceModeProvider.notifier)
            .select(DataSourceMode.hardware),
        isTrue,
      );
      expect(container.read(dataSourceModeProvider), DataSourceMode.hardware);
    });
  });

  group('Navigation destinations', () {
    test('contains the ten main modules in order', () {
      expect(appDestinations.map((d) => d.path).toList(), [
        AppRoutes.dashboard,
        AppRoutes.participants,
        AppRoutes.experiments,
        AppRoutes.tasks,
        AppRoutes.liveMonitor,
        AppRoutes.calibration,
        AppRoutes.history,
        AppRoutes.analytics,
        AppRoutes.reports,
        AppRoutes.settings,
      ]);
    });

    test('matches nested locations but not prefixes of other words', () {
      expect(destinationIndexFor('/participants'), 1);
      expect(destinationIndexFor('/participants/P-001'), 1);
      expect(destinationIndexFor('/participantsX'), isNull);
      expect(destinationIndexFor('/home'), isNull);
    });
  });

  group('ResponsiveGrid.columnsFor', () {
    test('reflows by width and clamps to bounds', () {
      expect(ResponsiveGrid.columnsFor(300, 220, 6), 1);
      expect(ResponsiveGrid.columnsFor(456, 220, 6), 2);
      expect(ResponsiveGrid.columnsFor(5000, 220, 6), 6);
      expect(ResponsiveGrid.columnsFor(0, 220, 6), 1);
    });
  });
}
