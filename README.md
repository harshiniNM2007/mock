# MedCabinet

MedCabinet is a Flutter app that helps families keep a simple inventory of medicines stored at home. Add and update a medicine, note who it belongs to, track the quantity on hand and expiry date, and review household reminders.

## Features

- Add, edit, search, and remove medicine records.
- Organize the cabinet by family member.
- Show saved-inventory counts for total, low-stock, expiring-soon, and expired medicines, with medicine lists and disposal guidance for expired items.
- Save the cabinet locally on the device with SharedPreferences; no account or network connection is required.
- Use a consistent blue-and-white Material 3 interface with rounded cards, simple typography, and shared screen headers across Android and the web.

Reminders are organizational only. They are not dosing advice or scheduled notifications; follow product labels and guidance from a healthcare professional.

## App architecture

The app is split into UI, state, model, and persistence responsibilities. `MedCabinetApp` sets up the theme and injects a `MedicineRepository`; `MedicineProvider` owns loading and cabinet updates; screens render the provider's data and send user actions back to it. `LocalMedicineStorage` implements the repository using SharedPreferences, so the UI and state layer do not depend on a particular storage implementation.

### Screens and navigation

| Destination | Purpose |
|---|---|
| **Home** | Welcome dashboard with total, low-stock, expiring-soon, and expired counts; medicine attention cards; a disposal reminder; and destination shortcuts. |
| **Medicines** | Search, review, add, edit, and remove household medicines. |
| **First Aid** | Brief general first-aid reference with emergency-care guidance. |
| **Alerts** | Review medicines nearing expiry and medicines with low stock. |
| **Settings** | Switch between light and dark appearance and review local-storage details. |

The five destinations use a Material navigation bar. Home shortcuts open their matching destination. Adding and editing use a shared medicine form dialog; medicine cards reuse the same edit/remove actions on the Medicines and Alerts screens.

### Medicine model

`Medicine` is the persisted record: `id`, `name`, `type`, `strength`, `quantity`, `member`, `expiryDate`, and `storageLocation`. It owns JSON serialization and date-based expiry helpers. Older locally saved records are read with safe defaults for the newly added fields. Family sections are derived from the `member` values, so no duplicated family inventory is stored.

### Source layout

```text
Source-Code/lib/
  app.dart                         # App setup and repository injection
  models/medicine.dart             # Medicine data model
  providers/medicine_provider.dart # Loading and CRUD state
  repositories/medicine_repository.dart
  screens/                         # Home shell and destination screens
  services/local_medicine_storage.dart
  theme/app_theme.dart
  widgets/                         # Reusable medicine card and form
```

## Run

Requires Flutter and Dart. Android builds additionally require the Android SDK and an emulator or device.

```powershell
cd Source-Code
flutter pub get
flutter run
```

Run in Chrome:

```powershell
flutter run -d chrome
```

## Verify

From `Source-Code/`:

```powershell
flutter analyze
flutter test
```
