import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_cognitive_glove/app.dart';
import 'package:smart_cognitive_glove/core/app_mode/data_source_mode.dart';
import 'package:smart_cognitive_glove/core/providers/clock_provider.dart';
import 'package:smart_cognitive_glove/core/providers/shared_preferences_provider.dart';
import 'package:smart_cognitive_glove/shared/widgets/charts/bar_chart.dart';
import 'package:smart_cognitive_glove/shared/widgets/charts/time_series_chart.dart';

final fixedNow = DateTime(2026, 11, 5, 12);

class _HardwareMode extends DataSourceModeController {
  @override
  DataSourceMode build() => DataSourceMode.hardware;
}

Future<void> pumpApp(
  WidgetTester tester, {
  required Size size,
  List overrides = const [],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        clockProvider.overrideWithValue(() => fixedNow),
        ...overrides,
      ],
      child: const App(),
    ),
  );
  await tester.pumpAndSettle();
}

const desktop = Size(1440, 1000);

/// Tall enough that the lazily built page list builds every section.
const tallDesktop = Size(1440, 3200);
const phone = Size(390, 844);

void main() {
  group('App shell (desktop)', () {
    testWidgets('opens on the dashboard with labelled sidebar', (tester) async {
      await pumpApp(tester, size: desktop);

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

    testWidgets('navigates to a planned module from the sidebar',
        (tester) async {
      await pumpApp(tester, size: desktop);

      await tester.tap(find.text('Live Monitor'));
      await tester.pumpAndSettle();

      expect(find.text('Live Sensor Monitor'), findsOneWidget);
      expect(find.text('Planned capabilities'), findsOneWidget);
    });

    testWidgets('settings: switching to light theme', (tester) async {
      await pumpApp(tester, size: desktop);

      await tester.tap(find.text('Settings').first);
      await tester.pumpAndSettle();
      expect(Theme.of(tester.element(find.text('Theme'))).brightness,
          Brightness.dark);

      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();
      expect(Theme.of(tester.element(find.text('Theme'))).brightness,
          Brightness.light);
    });
  });

  group('Dashboard (simulation mode)', () {
    testWidgets('labels everything as simulated and never claims hardware',
        (tester) async {
      await pumpApp(tester, size: tallDesktop);

      expect(find.text('Simulated data'), findsOneWidget); // header badge
      expect(find.textContaining('Simulated demo data'),
          findsOneWidget); // banner
      expect(find.text('Simulated'), findsNWidgets(4)); // one per chart
      expect(find.text('No device connected'), findsOneWidget);
      expect(find.text('Not connected'), findsOneWidget);
      expect(find.text('No hardware connections recorded'), findsOneWidget);
      expect(find.textContaining('Connected', findRichText: true),
          findsNothing);
    });

    testWidgets('shows computed metrics, charts and recent activity',
        (tester) async {
      await pumpApp(tester, size: tallDesktop);

      expect(find.text('No data yet'), findsNothing);
      expect(find.text('ms'), findsWidgets);
      expect(find.byType(TimeSeriesChart), findsNWidgets(3));
      expect(find.byType(SimpleBarChart), findsOneWidget);
      expect(find.text('Recent sessions'), findsOneWidget);
      expect(find.textContaining('P-0'), findsWidgets);
      expect(find.textContaining('in last 30 days'), findsOneWidget);
    });

    testWidgets('range selector recomputes the period', (tester) async {
      await pumpApp(tester, size: desktop);

      await tester.tap(find.text('7 days'));
      await tester.pumpAndSettle();
      expect(find.textContaining('in last 7 days'), findsOneWidget);
      expect(find.textContaining('vs prev. 7d'), findsWidgets);
    });

    testWidgets('chart hover shows a read-out without errors', (tester) async {
      await pumpApp(tester, size: desktop);

      final chart = find.byType(TimeSeriesChart).first;
      final gesture =
          await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: tester.getCenter(chart));
      await gesture.moveTo(tester.getCenter(chart) + const Offset(40, 0));
      await tester.pump();
      await gesture.removePointer();
      expect(tester.takeException(), isNull);
    });
  });

  group('Dashboard (hardware mode)', () {
    testWidgets('shows honest empty state, no simulated data',
        (tester) async {
      await pumpApp(tester, size: tallDesktop, overrides: [
        hardwareTransportAvailableProvider.overrideWithValue(true),
        dataSourceModeProvider.overrideWith(_HardwareMode.new),
      ]);

      expect(find.text('Hardware data'), findsOneWidget);
      expect(find.textContaining('Simulated demo data'), findsNothing);
      expect(find.text('No recorded sessions yet'), findsOneWidget);
      expect(find.text('Offline'), findsOneWidget);
      expect(find.byType(TimeSeriesChart), findsNothing);
    });
  });

  group('Responsive layouts', () {
    for (final size in const [Size(390, 844), Size(820, 1180), Size(1920, 1080)]) {
      testWidgets('dashboard renders without overflow at $size',
          (tester) async {
        await pumpApp(tester, size: size);
        expect(find.text('Dashboard'), findsWidgets);

        // Scroll through the whole page so every section is laid out.
        await tester.scrollUntilVisible(
          find.textContaining('does not measure brain activity'),
          400,
          scrollable: find
              .descendant(
                  of: find.byType(CustomScrollView),
                  matching: find.byType(Scrollable))
              .first,
        );
        await tester.pumpAndSettle();
        expect(find.text('Quick actions'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('mobile uses a drawer for navigation', (tester) async {
      await pumpApp(tester, size: phone);

      expect(find.byTooltip('Open navigation menu'), findsOneWidget);
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Calibration'));
      await tester.pumpAndSettle();
      expect(find.text('Planned capabilities'), findsOneWidget);
    });
  });
}
