import '../models/medicine.dart';

abstract interface class MedicineRepository {
  Future<List<Medicine>> load();
  Future<void> save(List<Medicine> medicines);
}
