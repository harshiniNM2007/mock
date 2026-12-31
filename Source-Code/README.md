# MedCabinet Flutter app

The app source is in `lib/`, arranged by responsibility:

```text
lib/
  app.dart
  models/
  providers/
  repositories/
  screens/       Home shell, Cabinet, Reminders, Family
  services/      Local SharedPreferences adapter
  theme/
  widgets/       Reusable medicine card and form
```

`MedicineProvider` coordinates UI state through the `MedicineRepository`
contract. `LocalMedicineStorage` provides its on-device implementation. The
top-level README describes the screen flow and medicine fields.

Run all commands from this directory:

```powershell
flutter pub get
flutter run
flutter analyze
flutter test
```

For Chrome, run `flutter run -d chrome`. For an Android device, install the Android SDK and start an emulator or connect a device first.
