import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_cognitive_glove/app.dart';
import 'package:smart_cognitive_glove/core/providers/shared_preferences_provider.dart';

Future<void> pumpApp(WidgetTester tester, {required Size size}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const App(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('App shell (desktop)', () {
    testWidgets('opens on the dashboard with labelled sidebar', (tester) async {
      await pumpApp(tester, size: const Size(1440, 1000));

      expect(find.text('Motor and cognitive-task measurement overview'),
          findsOneWidget);
      for (final label in [
        'Participants',
        'Experiments',
        'Tasks',
        'Live Monitor',
        'Calibration',
        'History',
        'Analytics',
        'Reports',
        'Settings',
      ]) {
        expect(find.text(label), findsWidgets, reason: label);
      }
    });

    testWidgets('labels data as simulated and never claims a connection',
        (tester) async {
      await pumpApp(tester, size: const Size(1440, 1000));

      expect(find.text('Simulated data'), findsOneWidget);
      expect(find.text('No device connected'), findsOneWidget);
      expect(find.text('Not connected'), findsOneWidget);
      expect(find.textContaining('Connected', findRichText: true),
          findsNothing);
    });

    testWidgets('dashboard metrics show empty state, not invented numbers',
        (tester) async {
      await pumpApp(tester, size: const Size(1440, 1000));
      expect(find.text('No data yet'), findsNWidgets(5));
    });

    testWidgets('navigates to a planned module from the sidebar',
        (tester) async {
      await pumpApp(tester, size: const Size(1440, 1000));

      await tester.tap(find.text('Live Monitor'));
      await tester.pumpAndSettle();

      expect(find.text('Live Sensor Monitor'), findsOneWidget);
      expect(find.text('Planned capabilities'), findsOneWidget);
    });

    testWidgets('settings: switching to light theme', (tester) async {
      await pumpApp(tester, size: const Size(1440, 1000));

      await tester.tap(find.text('Settings').first);
      await tester.pumpAndSettle();
      expect(
          Theme.of(tester.element(find.text('Theme'))).brightness,
          Brightness.dark);

      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();
      expect(
          Theme.of(tester.element(find.text('Theme'))).brightness,
          Brightness.light);
    });
  });

  group('App shell (mobile)', () {
    testWidgets('uses a drawer for navigation', (tester) async {
      await pumpApp(tester, size: const Size(390, 844));

      expect(find.byTooltip('Open navigation menu'), findsOneWidget);
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Calibration'));
      await tester.pumpAndSettle();
      expect(find.text('Planned capabilities'), findsOneWidget);
    });
  });
}
