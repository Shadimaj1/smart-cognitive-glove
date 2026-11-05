# Smart Cognitive Glove

A smart wearable glove for cognitive task performance analysis using flex sensors,
motion tracking, and real-time data visualization.

The system measures hand movement, finger bending, reaction time, coordination and task
execution. It is a motor and cognitive-task **measurement** system: it does not measure brain
activity and does not provide medical diagnoses.

## Hardware

- ESP32 (ESP32-D0WD-V3), USB serial
- MPU6050 accelerometer + gyroscope
- Flex (bend) sensors on the fingers

The hardware is still being assembled; the app runs in **simulation mode** until a real
transport (USB serial / BLE) is implemented, and simulated data is always labelled.

## Repository layout

| Path | Contents |
|---|---|
| `app/` | Flutter application (desktop, web, mobile) — Riverpod 3, GoRouter, freezed, Material 3 |
| `app/docs/` | Development notes, starting with the Phase 0/1 audit |

## Running the app

Requirements: Flutter 3.47+ (Dart 3.13+). On Windows enable Developer Mode for plugin builds.

```bash
cd app
flutter pub get
dart run build_runner build
flutter run -d chrome        # or: -d windows
```

Windows helpers in `app/tool/`:

- `verify.bat` — pub get, l10n, code generation, analyze, tests (logs in `tool/logs/`)
- `run_web.bat` — serves the app at http://localhost:8080
- `screenshots.bat` — renders reference screenshots of the main screens
- `build_web.bat` — release web build into `build/web` (CanvasKit bundled, works offline)

## Status

| Phase | Scope | Status |
|---|---|---|
| 0 | Repository audit, dependency / code-generation fix | Done |
| 1 | Theme, routing, responsive shell, reusable components | Done |
| 1b | Complete Dashboard (simulated data, charts, responsive) | Done |
| 2 | Local storage, participants, experiments | Next |
| 3 | Task engine (reaction time, finger movement, coordination, hold position) | Planned |
| 4 | Sensor models, mock source, live monitor | Planned |
| 5 | Calibration, local storage, CSV export | Planned |
| 6 | Analytics, history, reports | Planned |
| 7 | ESP32 protocol, USB serial / BLE transports | Planned |

The app started from
[momentous-developments/flutter-starter-app](https://github.com/momentous-developments/flutter-starter-app);
its history is preserved under `app/`.
