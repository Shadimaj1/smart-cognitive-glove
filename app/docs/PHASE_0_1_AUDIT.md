# Smart Cognitive Glove — Phase 0 audit & Phase 1 foundation

Date: 2026-11-05 · Toolchain on the dev machine: Flutter 3.47.7 (stable), Dart 3.13.5, Windows 11.

## 1. Repository layout (as found)

```
smart-cognitive-glove/            git repo, branch main, NO commits yet; everything untracked
├── .gitattributes                * text=auto
├── smart-cognitive-glove/        nested clone of github.com/Shadimaj1/smart-cognitive-glove (README only)
└── flutter-starter-app/          nested clone of github.com/momentous-developments/flutter-starter-app
                                  (origin still points at the TEMPLATE repo, not yours)
```

Consequences:
* Your own GitHub repo (`Shadimaj1/smart-cognitive-glove`) does not contain the app.
  `flutter-starter-app/.git` has `origin = momentous-developments/flutter-starter-app`, so a
  plain `git push` from the app folder would target the template repo (you do not have rights,
  but it is still the wrong remote).
* The outer folder is a third, empty repository.
* Recommended (not done — needs your decision): make `flutter-starter-app` history part of your
  repo, e.g. `git remote rename origin template` + `git remote add origin
  https://github.com/Shadimaj1/smart-cognitive-glove.git`, then decide whether the outer empty repo
  and the README-only clone are still needed.

Working tree of `flutter-starter-app` before this work:
* Almost every file showed as modified — **line endings only** (CRLF vs LF; `git diff
  --ignore-cr-at-eol` is empty for them).
* Real changes: `analysis_options.yaml` (+ analyzer excludes), `pubspec.lock` (re-resolved),
  and **9 generated files deleted** (`*.freezed.dart`, `*.g.dart`). These were committed in the
  template and were removed by a failed `build_runner --delete-conflicting-outputs` run.
  They are still recoverable with `git checkout -- <file>`, but are no longer needed (see §3).

## 2. Architecture of the starter (preserved)

* `lib/core` — constants, error handling (`GlobalErrorHandler`, `ErrorBoundary`), models
  (freezed + json_serializable), providers, GoRouter, theme, `MockApiService`.
* `lib/features/<feature>/{data,presentation/{pages,providers,widgets}}` — auth (mock),
  dashboard, forms, home/showcases, notifications, onboarding, settings, users.
* `lib/shared/widgets` — skeletons, error widgets, file upload, custom UI components.
* `lib/l10n` — ARB (en/es/fr), `generate: true`, `synthetic-package: false` (generated Dart
  committed under `lib/l10n`).
* Riverpod usage: 1 `@riverpod` generated provider (locale), the rest manual
  `StateNotifierProvider` / `StateProvider` / `FutureProvider` / `Provider`.
* Unused dependencies: `supabase_flutter`, `dio`, `flutter_dotenv`, `flutter_secure_storage`,
  `equatable` (no imports anywhere in `lib/`). `google_fonts` used only for the theme font.
* `test/widget_test.dart` was the default counter test referencing a non-existent `MyApp` — it
  could never compile.

## 3. Dependency / code-generation diagnosis

Baseline run (`tool/verify.bat`, logs in `tool/logs/baseline/`):

| Step | Result |
|---|---|
| `flutter pub get` | OK (resolved analyzer **7.6.0**, riverpod_generator 2.6.4, freezed 2.5.8, source_gen 2.0.0) |
| `flutter gen-l10n` | OK |
| `dart run build_runner build` | **Failed then hung** (killed after ~6 min) |

Errors reproduced exactly:
```
W SDK language version 3.13.0 is newer than `analyzer` language version 3.9.0.
E riverpod_generator on lib/app.dart:
  Exception: Missing implementation of visitDotShorthandPropertyAccess
```

Root cause: the template pins the **Riverpod 2 / freezed 2 generator generation**
(`riverpod_generator ^2.5`, `freezed ^2.5`, `json_serializable ^6.8`). Those versions cap
`analyzer` below 8, and analyzer 7.x only understands Dart language ≤ 3.9. Flutter 3.47 ships
Dart 3.13, whose AST contains nodes (dot-shorthands) that riverpod_analyzer_utils 0.5.x's
visitor does not implement → crash. `flutter pub upgrade` cannot fix it inside the existing
caret ranges; it needs a major-version move of the generator stack.

### Fix applied (targeted, not "upgrade everything")

| Package | Before | After | Why |
|---|---|---|---|
| sdk constraint | ^3.8.1 | ^3.13.0 | matches installed SDK; required by freezed 4 |
| flutter_riverpod | ^2.5.1 | ^3.4.3 | riverpod_generator 4 requires Riverpod 3 |
| riverpod_annotation | ^2.5.1 | ^4.0.7 | pairs with riverpod_generator 4 |
| riverpod_generator | ^2.5.1 | ^4.0.9 | supports analyzer 13–14 (Dart 3.13) |
| freezed / freezed_annotation | ^2.5.0 / ^2.4.0 | ^4.0.3 / ^3.1.0 | analyzer 14 support |
| json_serializable / json_annotation | ^6.8.0 / ^4.9.0 | ^6.15.2 / ^4.12.0 | analyzer ≤14, source_gen 4 |
| build_runner | ^2.4.11 | ^2.16.2 | newest line compatible with riverpod_generator 4.0.9 (build <5) |
| supabase_flutter, dio, flutter_dotenv, flutter_secure_storage, equatable | present | removed | unused; no backend (local-first) |
| google_fonts | ^6.2.0 | removed | fonts bundled in `assets/fonts` → works offline |
| go_router, flutter_lints, shared_preferences, flutter_animate, cached_network_image, file_picker, intl | — | unchanged | working; no reason to move |

Source migrations required by those majors (kept minimal):
* freezed ≥3: `@freezed class X with _$X` → `@freezed abstract class X with _$X`
  (dashboard_stats, notification, user, auth_provider).
* Riverpod 3: `StateNotifier`, `StateNotifierProvider`, `StateProvider` now come from
  `package:flutter_riverpod/legacy.dart` (auth, users, notifications providers, router).
* Locale provider rewritten as `@Riverpod(keepAlive: true) class AppLocale` →
  generated `appLocaleProvider` (riverpod_generator 3+ naming), reading prefs synchronously.
* Theme provider: freezed `ThemeState` + auth-gated persistence replaced by a plain
  `Notifier<ThemeMode>` (dark default, always persisted).

## 4. Phase 1 — foundation delivered

* **Theme** (`lib/core/theme/`): `AppColors` ThemeExtension with the specified dark palette
  (+ contrast-adjusted light palette), `AppTheme.dark()/light()`, `AppSpacing`/`AppRadius`/
  `AppBreakpoints`. Inter for UI, JetBrains Mono (tabular figures) for numeric read-outs.
* **Routing** (`lib/core/router/`): `AppRoutes` + `appDestinations` (10 modules, grouped
  Overview / Research / Hardware / Data / System). App opens on `/dashboard`; onboarding no
  longer gates. Starter pages kept at their old paths, reachable from Settings → Developer
  (starter dashboard moved to `/showcase/dashboard`).
* **Shell** (`lib/shared/layout/`): labelled sidebar ≥1100 px, icon sidebar ≥720 px, app bar +
  drawer below. Sidebar footer always shows the data-source mode.
* **Data-source mode** (`lib/core/app_mode/`): `simulation` by default; `hardware` is refused
  until a transport exists (`hardwareTransportAvailableProvider`, flipped in Phase 7).
* **Components** (`lib/shared/widgets/app/`): PageScaffold/PageHeader, SectionCard,
  MetricTile (shows “—” + “No data yet” instead of fake numbers), StatusPill, EmptyState,
  DataSourceBadge, ResponsiveGrid.
* **Screens**: Dashboard layout with honest empty states and real device status
  (“Not connected”); Settings (theme, language, data source, about/disclaimer, developer);
  `PlannedModulePage` for modules scheduled in later phases (lists the planned capabilities —
  no non-functional controls).

## 5. Verification

`tool/verify.bat` runs, on the Windows toolchain, and logs to `tool/logs/`:
`flutter pub get` → `flutter gen-l10n` → `dart run build_runner build --delete-conflicting-outputs`
→ `flutter analyze` → `flutter test` (optional `build` arg adds `flutter build web`).

Results of the post-fix run are recorded in `tool/logs/status.txt` and summarised in the
Phase report.

## 6. Next phase (Phase 2 — Core UI)

1. Local persistence decision (Drift/SQLite recommended: works on Windows, Android, iOS, web via
   wasm) + repository interfaces (`ParticipantRepository`, `ExperimentRepository`).
2. Freezed models: Participant, Experiment, ExperimentTask, ExperimentSession.
3. Participants module (CRUD, search/filter, anonymous IDs).
4. Experiments module (states Draft → Ready → Running → Completed / Cancelled).
5. Dashboard wired to repositories; charts (fl_chart) with simulated data clearly labelled.
