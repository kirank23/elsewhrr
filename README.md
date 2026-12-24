# Elsewhrr

**Elsewhrr is a marketplace for offbeat local experiences in India.** Find something unusual near you, book it with trusted hosts and split the cost with friends.

The Flutter project `elsewhrr` holds the customer app, host mode and admin panel in one codebase. It is a demo: it runs fully offline on mock data and a mock payment gateway.

**Current state (20 Dec 2026):** the mock app is implemented through the host/admin milestone and the flow-fix work. The current discovery implementation includes list and swipe views, mood/date/price filters, saved cards, two-week skipped-card suppression and golden/widget coverage.

## Run it

```sh
flutter pub get
dart run build_runner build -d
flutter run                 # add -d chrome for web
```

Built with Flutter 3.47.2. Use the Dart SDK that ships with Flutter.

- **Sign in:** any 10-digit mobile number, OTP `123456`.
- **Demo controls:** long-press the version line in Profile three times, or open `/demo`. Switch user, time travel, trigger events, simulate errors, reset data.
- **Walkthrough:** [DEMO_SCRIPT.md](DEMO_SCRIPT.md), about 7 minutes.

## Test

```sh
flutter analyze
flutter test                                    # everything, including goldens (macOS)
flutter test --exclude-tags golden              # other operating systems
flutter test --update-goldens --tags golden     # regenerate goldens
flutter test integration_test/demo_flow_test.dart -d DEVICE_ID
flutter drive --profile --driver=test_driver/integration_test.dart \
  --target=integration_test/performance_test.dart -d DEVICE_ID    # frame times
```

## Release builds

```sh
flutter build apk --release
flutter build web --release --no-web-resources-cdn
```

`--no-web-resources-cdn` serves CanvasKit from the build itself, so the web app makes no outside requests.

## Names and links

- App id on Android, iOS and macOS: `com.elsewhrr.app`
- Deep links: `elsewhrr://experience/<slug>` and `https://elsewhrr.com/...`

## Where things are

- [docs/README.md](docs/README.md): documentation map and source-of-truth order
- [docs/03 Design system/DESIGN_SYSTEM.md](docs/03%20Design%20system/DESIGN_SYSTEM.md): current visual and interaction specification
- [docs/04 Build prompts/Elsewhrr-flutter-mock-build-prompt.md](docs/04%20Build%20prompts/Elsewhrr-flutter-mock-build-prompt.md): mock-app implementation specification
- [docs/04 Build prompts/FLOW_FIXES_UPDATE_PROMPT.md](docs/04%20Build%20prompts/FLOW_FIXES_UPDATE_PROMPT.md): completed flow-fix reference
- [DECISIONS.md](DECISIONS.md): decisions and deviations, by milestone
- `test/goldens/files/`: screenshots of the key screens
- `lib/domain/`: business rules in pure Dart
- `lib/data/providers.dart`: the only place that binds repositories to their mock implementations
- `supabase/`: the real database files and their checks (see `supabase/README.md`). The app isn't connected to it yet
- `docs/05 Backend/app_model_schema.sql`: the schema the models were generated from (`tool/gen_models.py`)
