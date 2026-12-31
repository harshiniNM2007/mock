import 'package:material_ui/material_ui.dart';

import 'providers/medicine_provider.dart';
import 'repositories/medicine_repository.dart';
import 'screens/home_screen.dart';
import 'services/local_medicine_storage.dart';
import 'theme/app_theme.dart';

class MedCabinetApp extends StatefulWidget {
  const MedCabinetApp({super.key, this.repository});

  final MedicineRepository? repository;

  @override
  State<MedCabinetApp> createState() => _MedCabinetAppState();
}

class _MedCabinetAppState extends State<MedCabinetApp> {
  late final MedicineProvider _medicineProvider;
  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _medicineProvider = MedicineProvider(
      widget.repository ?? LocalMedicineStorage(),
    );
  }

  @override
  void dispose() {
    _medicineProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MedCabinet',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      themeAnimationDuration: Duration.zero,
      home: HomeScreen(
        medicineProvider: _medicineProvider,
        isDarkMode: _isDarkMode,
        onDarkModeChanged: (value) => setState(() => _isDarkMode = value),
      ),
    );
  }
}
