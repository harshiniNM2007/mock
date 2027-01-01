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

The Medicines screen supports name search, type and status filters, and sorting
by expiry date or quantity. Expired and expiring-soon medicines are grouped
separately. The medicine form can scan a package barcode with the device camera;
the scanned value stays editable, and all other details can still be entered
manually. Medicine and barcode data remain stored locally. Alerts separates
expired medicines, medicines expiring within 30 days, and later expiry dates,
showing the date and warning for each saved medicine.

Run all commands from this directory:

```powershell
flutter pub get
flutter run
flutter analyze
flutter test
```

For Chrome, run `flutter run -d chrome`. For an Android device, install the Android SDK and start an emulator or connect a device first.
