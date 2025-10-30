# Copilot Instructions for `ukk_jobsueeker`

This document provides guidance for AI coding agents working on the `ukk_jobsueeker` Flutter project. It outlines the project's architecture, workflows, and conventions to ensure productive contributions.

## Project Overview
- **Framework**: This is a Flutter project targeting multiple platforms: Android, iOS, Linux, macOS, Windows, and Web.
- **Purpose**: The project appears to be a job seeker application.
- **Key Directories**:
  - `lib/`: Contains the main Dart code, including `main.dart` as the entry point.
  - `android/`, `ios/`, `linux/`, `macos/`, `windows/`, `web/`: Platform-specific configurations and assets.
  - `test/`: Contains test files, such as `widget_test.dart`.

## Developer Workflows

### Building the Project
- Use `flutter build <platform>` to build the project for a specific platform. For example:
  ```bash
  flutter build apk
  flutter build ios
  ```

### Running the Project
- Use `flutter run` to run the project on a connected device or emulator.
- Specify a platform if needed, e.g., `flutter run -d chrome` for web.

### Testing
- Tests are located in the `test/` directory.
- Run tests using:
  ```bash
  flutter test
  ```

### Debugging
- Use `flutter debug` for debugging.
- For platform-specific debugging, use tools like Android Studio or Xcode.

## Project-Specific Conventions
- **State Management**: If state management libraries (e.g., Provider, Riverpod) are used, ensure consistency with existing patterns.
- **Linting**: The project uses `analysis_options.yaml` for linting rules. Follow the defined rules to maintain code quality.
- **Assets**: Platform-specific assets (e.g., launch images) are located in respective directories like `ios/Runner/Assets.xcassets`.

## Integration Points
- **Backend**: Ensure API calls are consistent with the defined models and services. Use libraries like `http` or `dio` for network requests.
- **Plugins**: Check `pubspec.yaml` for dependencies and ensure proper integration of Flutter plugins.

## Examples
- **Entry Point**: `lib/main.dart` contains the `main()` function and initializes the app.
- **Widget Tests**: `test/widget_test.dart` provides examples of writing widget tests.

## External Resources
- [Flutter Documentation](https://docs.flutter.dev/)
- [Dart API Reference](https://api.dart.dev/)

---

If you encounter any issues or need clarification, consult the `README.md` or reach out to the project maintainers.