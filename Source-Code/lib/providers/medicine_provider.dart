import 'package:material_ui/material_ui.dart';

import '../models/medicine.dart';
import '../repositories/medicine_repository.dart';

class MedicineProvider extends ChangeNotifier {
  MedicineProvider(this._storage);

  final MedicineRepository _storage;
  List<Medicine> _medicines = [];
  bool _isLoading = true;
  Object? _loadError;

  List<Medicine> get medicines => List.unmodifiable(_medicines);
  bool get isLoading => _isLoading;
  Object? get loadError => _loadError;

  Future<void> load() async {
    _isLoading = true;
    _loadError = null;
    notifyListeners();
    try {
      _medicines = await _storage.load();
    } on Exception catch (error) {
      _loadError = error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> add(Medicine medicine) => _save([..._medicines, medicine]);

  Future<void> update(Medicine updatedMedicine) => _save(
    _medicines
        .map(
          (medicine) =>
              medicine.id == updatedMedicine.id ? updatedMedicine : medicine,
        )
        .toList(),
  );

  Future<void> remove(String medicineId) =>
      _save(_medicines.where((medicine) => medicine.id != medicineId).toList());

  Future<void> _save(List<Medicine> medicines) async {
    await _storage.save(medicines);
    _medicines = medicines;
    notifyListeners();
  }
}
