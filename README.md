# PG Management SaaS (Flutter Dashboard)

A simple Flutter Paying Guest (PG) management dashboard with sample data:
- **Total Beds**
- **Occupied**
- **Vacant**
- **Rent Due** (with interactive Paid/Pending toggle and room occupancy overview)

## CI / Debug APK Build

The GitHub Actions workflow in `.github/workflows/build-android-apk.yml` automatically:
1. Creates the `android/` project files via `flutter create --platforms=android --project-name pg_management_saas .` if missing.
2. Runs `flutter pub get`, `flutter analyze`, and `flutter build apk --debug`.
3. Uploads `build/app/outputs/flutter-apk/app-debug.apk` as a workflow artifact (`app-debug-apk`).
