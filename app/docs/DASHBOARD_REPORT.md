# Implementation report: Phase 0 + 1 and the complete Dashboard

Date: 2026-11-05 · Toolchain: Flutter 3.47.7 / Dart 3.13.5 (Windows 11)

## 1. Phase 0 status (dependency and code generation)

Fixed earlier (see `PHASE_0_1_AUDIT.md`) and re-verified in this round:
`flutter pub get` OK · `flutter gen-l10n` OK · `dart run build_runner build` OK
(riverpod_generator 4.0.9, freezed 4.0.3, json_serializable 6.15) · no analyzer/SDK mismatch.

## 2. Features completed in this round

### Dashboard (`/dashboard`)
- **Summary cards (6):** Participants, Sessions (all-time + in period), Avg reaction time
  (with % change vs the previous period, green when it improves), Avg accuracy (with change),
  Experiments, Device (shows "Simulator" / "Offline"; never "connected").
- **Charts (4):** Reaction time trend (daily mean; median and SD in the subtitle), Accuracy over
  time, Session performance (accuracy of the last 14 sessions, coloured by task) and Motor
  performance trends (movement accuracy + hold stability). Hover or tap shows a read-out.
- **Time range:** 7 / 30 / 90 days (short 7d / 30d / 90d labels on phones).
- **Recent activity:** recent sessions (participant, task, protocol, time ago, accuracy, mean RT,
  simulated icon), recent participants (anonymous code, age group, sessions), device connections
  (honest empty state; simulator activity is deliberately not listed as a connection).
- **Device status** panel (ESP32 / MPU6050 / flex sensors / stream: all honestly not connected).
- **Quick actions:** Start New Experiment, Add Participant, Connect Device, View Analytics.
- **States:** loading placeholders, error with Retry, and an empty state for hardware mode
  (no recorded sessions yet).
- **Simulation labelling:** a header badge, a banner explaining the data is not measurements, a
  "Simulated" pill on each chart and an icon on each session row.

### Architecture (clean separation)
- `core/domain`: `DataOrigin`, `TaskKind`, freezed `SessionRecord` (accuracy, error rate,
  RT mean/median) and `ParticipantSummary`.
- `core/analytics/descriptive_stats.dart`: mean, median, sample SD, min, max, percent change
  (null for empty input, never a fake 0).
- `core/simulation/simulated_research_data.dart`: seeded, deterministic simulator (14
  participants, about 120 days, right-skewed RTs ~250–450 ms, practice effect, misses, false starts
  and errors). Everything is marked `DataOrigin.simulated`.
- `features/glove_dashboard/domain`: `DashboardRepository` interface, freezed
  `DashboardSnapshot`, and a pure `DashboardAggregator` that holds all dashboard business logic
  (period split, pooled trial-level statistics, daily trends).
- `features/glove_dashboard/data`: `SimulatedDashboardRepository` and
  `EmptyDashboardRepository` (hardware mode until storage exists).
- Providers: the repository is chosen by data-source mode (DI point), plus range notifier,
  snapshot FutureProvider and an injectable `clockProvider`.
- Reusable charts in `shared/widgets/charts`: `TimeSeriesChart`, `SimpleBarChart`,
  `ChartLegend` and `NiceScale` (custom-painted; no new dependency).
- `core/utils/formatters.dart` keeps display rules (ms, %, change, relative time) out of widgets.

### Other
- `MetricTile`: trend caption colour and an optional header badge.
- Sidebar footer always says "No device connected" (it previously said "ESP32 glove" in hardware
  mode).
- Web tab title, manifest name and colours: "Smart Cognitive Glove" (was `flutter_starter`).
- `tool/screenshots/screenshot_test.dart`: fixed clock, plus full-page desktop and phone shots.

## 3. Files changed in this round

New:
```
lib/core/domain/research_enums.dart
lib/core/domain/session_record.dart                 (+ generated .freezed.dart)
lib/core/analytics/descriptive_stats.dart
lib/core/simulation/simulated_research_data.dart
lib/core/providers/clock_provider.dart
lib/core/utils/formatters.dart
lib/features/glove_dashboard/domain/dashboard_repository.dart
lib/features/glove_dashboard/domain/dashboard_snapshot.dart   (+ generated .freezed.dart)
lib/features/glove_dashboard/domain/dashboard_aggregator.dart
lib/features/glove_dashboard/data/dashboard_repositories.dart
lib/features/glove_dashboard/presentation/providers/dashboard_providers.dart
lib/features/glove_dashboard/presentation/widgets/dashboard_metrics.dart
lib/features/glove_dashboard/presentation/widgets/dashboard_charts.dart
lib/features/glove_dashboard/presentation/widgets/recent_activity.dart
lib/features/glove_dashboard/presentation/widgets/simulated_data_banner.dart
lib/shared/widgets/charts/chart_scale.dart
lib/shared/widgets/charts/time_series_chart.dart
lib/shared/widgets/charts/bar_chart.dart
test/core/analytics_and_charts_test.dart
test/features/glove_dashboard/dashboard_logic_test.dart
```
Modified:
```
lib/features/glove_dashboard/presentation/pages/glove_dashboard_page.dart  (rewritten)
lib/shared/widgets/app/metric_tile.dart
lib/shared/layout/app_sidebar.dart
test/widget_test.dart                                                     (rewritten)
tool/screenshots/screenshot_test.dart
web/index.html, web/manifest.json
```
Unchanged: the starter architecture (`core/`, `features/<feature>/{data,domain,presentation}`,
Riverpod, GoRouter, l10n, error handling, the starter showcase pages).

## 4. Tests executed (Windows, `tool/verify.bat`)

| Command | Result |
|---|---|
| `flutter pub get` | OK |
| `flutter gen-l10n` | OK |
| `dart run build_runner build` | OK |
| `flutter analyze` | **0 errors, 0 warnings**; 75 info lints, all in untouched starter files (unchanged count) |
| `flutter test` | **43 / 43 passed** |

Test coverage:
- **Descriptive statistics:** empty input, mean / median (odd and even), sample SD, percent change.
- **Chart scale:** nice bounds, the 0–100 ceiling, flat series. **Formatters:** relative time,
  signed change, values.
- **SessionRecord:** accuracy, error rate, RT mean and median.
- **Aggregator:**
  - current vs previous period and future-record exclusion;
  - pooled accuracy and RT;
  - daily trend ordering;
  - null metrics on empty data;
  - capped session-performance list;
  - session count per participant.
- **Simulator:** deterministic output; every record simulated; values plausible (RT 160–1500 ms,
  mean 250–450 ms, counts within bounds).
- **Providers:** simulation snapshot, range re-computation, and hardware mode giving the empty
  repository (no fake data).
- **Widgets:**
  - shell and navigation, settings theme switch;
  - simulated labelling, and no "Connected" claim anywhere;
  - computed metrics, 3 line charts and 1 bar chart, recent activity;
  - range selector, chart hover;
  - hardware-mode empty state;
  - full-page scroll at 390, 820 and 1920 px with no overflow or exceptions;
  - mobile drawer navigation.
- **Foundation (earlier):** theme and locale persistence, data-source guard, routes,
  ResponsiveGrid.

Visual check: `tool/screenshots.bat` renders with the real fonts (dark and light desktop,
desktop full page, tablet, phone and phone full page).

## 5. Remaining issues / notes

- The **75 info lints** are in starter files (`prefer_const_*`, deprecated `groupValue` /
  `value` / `surfaceVariant`, `avoid_print`). They are harmless; a clean-up pass is optional.
- **No persistence yet:** the dashboard reads the simulator. Real sessions need Phase 2/5 storage
  (Drift/SQLite recommended) behind the existing `DashboardRepository` interface.
- **Placeholder modules:** Participants, Experiments and other modules are still planned-module
  pages. Dashboard quick actions navigate to them.
- **Hardware not started (by design):** USB serial / BLE are untouched, as requested.
- **Windows Developer Mode** is needed for `flutter run -d windows` (symlink warning).
- **Not pushed yet:** changes since the last push (`b8c934d`) are only in the local
  `flutter-starter-app` folder.
