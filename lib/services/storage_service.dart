import 'package:hive_flutter/hive_flutter.dart';
import '../models/medicine.dart';

class StorageService {
  static const String _boxName = 'medicines_box';

  // Singleton pattern so we reuse the same Hive box everywhere.
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  late Box<Medicine> _box;
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(MedicineAdapter());
    }

    _box = await Hive.openBox<Medicine>(_boxName);
    _initialized = true;
  }

  List<Medicine> getAllMedicines() {
    return _box.values.toList();
  }

  Future<void> addMedicine(Medicine medicine) async {
    await _box.put(medicine.id, medicine);
  }

  Future<void> updateMedicine(Medicine medicine) async {
    await _box.put(medicine.id, medicine);
  }

  Future<void> deleteMedicine(String id) async {
    await _box.delete(id);
  }

  Medicine? getMedicine(String id) {
    return _box.get(id);
  }

  Future<void> clearAll() async {
    await _box.clear();
  }

  void close() {
    _box.close();
  }
}

