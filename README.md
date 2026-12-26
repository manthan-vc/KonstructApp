# konstruct

## iOS development

Runner targets iOS 17 and uses Flutter's generated Swift package. Run
`flutter pub get` and `flutter build ios --config-only` before opening
`ios/Runner.xcworkspace` on a new checkout. CocoaPods is no longer needed.

When the shared app version is older than the App Store version, specify the
iOS candidate version to avoid the mandatory update dialog. With one simulator
booted, the following commands reproduce the 1.1.3 (4) launch test.

```sh
flutter build ios --simulator --debug --build-name=1.1.3 --build-number=4
xcrun simctl install booted build/ios/iphonesimulator/Runner.app
xcrun simctl launch --terminate-running-process booted com.vibecopilot.konstruct
```

To check device compilation without signing, run
`flutter build ios --release --no-codesign --build-name=1.1.3 --build-number=4`.

When upgrading `google_mlkit_translation`, check the Swift package version in
the plugin's `Package.swift`. Keep `ios/Runner/MLKitTranslate_resource.bundle`
in Copy Bundle Resources and update it from the matching
[ML Kit SwiftPM release](https://github.com/d-date/google-mlkit-swiftpm/releases/tag/9.0.3).

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
