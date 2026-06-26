# eas_pab

A new Flutter project.

## GitHub Release Build

This project includes a GitHub Actions workflow that builds APK and IPA assets and attaches them to a GitHub Release.

### How it works

- When you push a git tag matching `v*` or trigger the workflow manually, GitHub Actions will:
  1. Checkout the repo.
  2. Install Flutter.
  3. Run `flutter pub get`.
  4. Build Android APK on `ubuntu-latest`.
  5. Build iOS IPA on `macos-latest` (unsigned, `--no-codesign`).
  6. Upload the generated `app-release.apk` and `Runner.ipa` to the release.

### Release instructions

1. Create and push a new tag:

```bash
git tag v1.0.0
git push origin v1.0.0
```

2. Open the release page for the tag on GitHub.

3. Download the generated assets from the release.

### Manual build commands

```bash
flutter clean
flutter pub get
flutter build apk --release
flutter build ipa --no-codesign
```

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
