import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/medicine.dart';
import '../repositories/medicine_repository.dart';

class LocalMedicineStorage implements MedicineRepository {
  static const _storageKey = 'medcabinet.medicines';

  @override
  Future<List<Medicine>> load() async {
    final preferences = await SharedPreferences.getInstance();
    final storedValue = preferences.getString(_storageKey);
    if (storedValue == null) return [];

    final decoded = jsonDecode(storedValue) as List<dynamic>;
    return decoded
        .map((item) => Medicine.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> save(List<Medicine> medicines) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _storageKey,
      jsonEncode(medicines.map((medicine) => medicine.toJson()).toList()),
    );
    if (!saved) {
      throw StateError('Local storage did not confirm the save.');
    }
  }
}
