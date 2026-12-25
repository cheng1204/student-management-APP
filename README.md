# Mini Student Management App

A responsive Flutter app for managing student records. It supports adding, editing, deleting, searching by name, and filtering by course. The starter records are stored in memory and reset when the app restarts.

## Requirements

- Flutter SDK with Dart 3.12.2 or newer
- Android Studio with an Android emulator, or a connected Android device

## Setup and run

From the project root:

```bash
flutter pub get
flutter run
```

If more than one device is connected, choose one with:

```bash
flutter devices
flutter run -d <device-id>
```

To run as a desktop app, enable the corresponding Flutter desktop target and use `flutter run -d windows` (or `macos` / `linux`).

## Using the app

- Search with the name field; matching is case-insensitive.
- Choose a course from the filter. Select **All** to show every course.
- Select **Add Student**, enter a name, course, and age, then save. Names and courses are required; age must be a whole number from 15 to 100.
- Use the edit or delete action on a student record. Delete asks for confirmation.
- On narrow screens, records appear as cards. On wide screens, they appear in a table.

## Project structure

- `lib/main.dart` contains the Student model, app entry point, student management state, validation form, and responsive layouts.
- `test/` is the Flutter test directory.

## Submission screenshot

Capture the running app on an emulator or device and save the screenshot in the project (for example, `screenshots/student-management.png`). Show the student list and search/filter controls; a second screenshot can show the add/edit form.
