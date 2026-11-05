// Renders reference screenshots of the main screens with the real bundled
// fonts. Not part of the regular `flutter test` run (lives outside test/).
//
// Run:  flutter test tool/screenshots/screenshot_test.dart --update-goldens
// Output: tool/screenshots/out/*.png
// Lives outside test/, so the analyzer flags test-only APIs; this IS a test.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_cognitive_glove/app.dart';
import 'package:smart_cognitive_glove/core/providers/clock_provider.dart';
import 'package:smart_cognitive_glove/core/providers/shared_preferences_provider.dart';
import 'package:smart_cognitive_glove/core/router/app_router.dart';

Future<void> _loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    final bytes = File(f).readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

Future<void> _loadFonts() async {
  await _loadFont('Inter', [
    'assets/fonts/Inter-Regular.ttf',
    'assets/fonts/Inter-Medium.ttf',
    'assets/fonts/Inter-SemiBold.ttf',
    'assets/fonts/Inter-Bold.ttf',
  ]);
  await _loadFont('JetBrainsMono', [
    'assets/fonts/JetBrainsMono-Regular.ttf',
    'assets/fonts/JetBrainsMono-Medium.ttf',
  ]);
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root != null) {
    final icons = File(
        '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (icons.existsSync()) {
      await _loadFont('MaterialIcons', [icons.path]);
    }
  }
}

Future<void> _shot(
  WidgetTester tester, {
  required String name,
  required Size size,
  String? location,
  Map<String, Object> prefs = const {},
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  SharedPreferences.setMockInitialValues(prefs);
  final sp = await SharedPreferences.getInstance();
  final container = ProviderContainer(
      overrides: [
    sharedPreferencesProvider.overrideWithValue(sp),
    clockProvider.overrideWithValue(() => DateTime(2026, 11, 5, 12)),
  ]);
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const App()),
  );
  await tester.pumpAndSettle();
  if (location != null) {
    container.read(routerProvider).go(location);
    await tester.pumpAndSettle();
  }
  await expectLater(
      find.byType(App), matchesGoldenFile('out/$name.png'));
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('dashboard desktop dark', (t) =>
      _shot(t, name: 'dashboard_desktop_dark', size: const Size(1440, 1000)));
  testWidgets('dashboard desktop light', (t) => _shot(t,
      name: 'dashboard_desktop_light',
      size: const Size(1440, 1000),
      prefs: {'theme_mode': 'light'}));
  testWidgets('dashboard desktop full page', (t) => _shot(t,
      name: 'dashboard_desktop_full', size: const Size(1440, 2000)));
  testWidgets('dashboard phone full page', (t) => _shot(t,
      name: 'dashboard_phone_full', size: const Size(390, 3600)));
  testWidgets('dashboard tablet', (t) =>
      _shot(t, name: 'dashboard_tablet', size: const Size(900, 1100)));
  testWidgets('dashboard phone', (t) =>
      _shot(t, name: 'dashboard_phone', size: const Size(390, 1400)));
  testWidgets('live monitor planned', (t) => _shot(t,
      name: 'planned_live_monitor',
      size: const Size(1440, 900),
      location: '/monitor'));
  testWidgets('settings', (t) => _shot(t,
      name: 'settings_desktop',
      size: const Size(1440, 1100),
      location: '/settings'));
}

