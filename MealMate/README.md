# MealMate

MealMate is a Flutter app project for logging restaurant meals. This repository
currently contains the Flutter starter screen; meal logging and backend
integration can be added as the next development steps.

## Set up in VS Code

1. Install the Flutter SDK and Android Studio. Android Studio supplies the
   Android SDK and emulator; alternatively, use a USB-connected Android device
   with developer options enabled.
2. Install Visual Studio Code and its **Flutter** extension. The Dart extension
   is installed automatically as a dependency.
3. Open the `MealMate` folder in VS Code using **File > Open Folder**.
4. In VS Code, open **Terminal > New Terminal** and run:

   ```powershell
   flutter doctor
   flutter pub get
   ```

   Follow any `flutter doctor` instructions for missing Android licenses or
   tools.
5. Start an Android emulator from Android Studio's Device Manager, or connect
   your phone. Select the device from VS Code's status bar.
6. Press **F5** to debug, or run this in the terminal:

   ```powershell
   flutter run
   ```

## Useful commands

Run the analyzer and tests from the project folder:

```powershell
flutter analyze
flutter test
```

The app uses Dart. Its entry point is `lib/main.dart`; dependencies are listed
in `pubspec.yaml`.
