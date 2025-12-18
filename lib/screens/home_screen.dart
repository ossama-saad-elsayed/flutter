import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/medicine.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';
import 'add_edit_medicine_screen.dart';
import '../widgets/medicine_card.dart';
import '../widgets/countdown_timer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final StorageService _storageService = StorageService();
  final NotificationService _notificationService = NotificationService();
  List<Medicine> _medicines = [];
  Medicine? _nextMedicine;

  @override
  void initState() {
    super.initState();
    _loadMedicines();
  }

  Future<void> _loadMedicines() async {
    await _storageService.init();
    final medicines = _storageService.getAllMedicines();
    setState(() {
      _medicines = medicines;
      _updateNextMedicine();
    });
  }

  void _updateNextMedicine() {
    if (_medicines.isEmpty) {
      _nextMedicine = null;
      return;
    }

    final now = DateTime.now();
    final currentTime = TimeOfDay.fromDateTime(now);

    Medicine? next;
    TimeOfDay? nextTime;

    for (var medicine in _medicines) {
      if (medicine.isTaken) continue;

      final timeParts = medicine.time.split(':');
      final medicineTime = TimeOfDay(
        hour: int.parse(timeParts[0]),
        minute: int.parse(timeParts[1]),
      );

      if (medicineTime.hour > currentTime.hour ||
          (medicineTime.hour == currentTime.hour &&
              medicineTime.minute > currentTime.minute)) {
        if (nextTime == null ||
            medicineTime.hour < nextTime.hour ||
            (medicineTime.hour == nextTime.hour &&
                medicineTime.minute < nextTime.minute)) {
          next = medicine;
          nextTime = medicineTime;
        }
      }
    }

    // إذا لم نجد دواء اليوم، نأخذ الأول غداً
    if (next == null && _medicines.isNotEmpty) {
      _medicines.sort((a, b) => a.time.compareTo(b.time));
      next = _medicines.firstWhere(
        (m) => !m.isTaken,
        orElse: () => _medicines.first,
      );
    }

    _nextMedicine = next;
  }

  Future<void> _addMedicine() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddEditMedicineScreen(),
      ),
    );

    if (result == true) {
      _loadMedicines();
    }
  }

  Future<void> _editMedicine(Medicine medicine) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditMedicineScreen(medicine: medicine),
      ),
    );

    if (result == true) {
      _loadMedicines();
    }
  }

  Future<void> _deleteMedicine(Medicine medicine) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm deletion'),
        content: Text('Are you sure you deleted it? ${medicine.name}؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('deleted', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      // إلغاء الإشعارات
      for (var id in medicine.notificationIds) {
        await _notificationService.cancelNotification(id);
      }

      await _storageService.deleteMedicine(medicine.id);
      _loadMedicines();
    }
  }

  Future<void> _toggleTaken(Medicine medicine) async {
    setState(() {
      medicine.isTaken = !medicine.isTaken;
    });
    await _storageService.updateMedicine(medicine);
    _updateNextMedicine();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Medication reminder 💊',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.deepPurple.shade400,
              Colors.deepPurple.shade50,
            ],
          ),
        ),
        child: Column(
          children: [
            if (_nextMedicine != null)
              CountdownTimer(medicine: _nextMedicine!),
            Expanded(
              child: _medicines.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.medication_liquid,
                            size: 80,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No added drugs',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Click the + button to add a new medication',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _medicines.length,
                      itemBuilder: (context, index) {
                        final medicine = _medicines[index];
                        return MedicineCard(
                          medicine: medicine,
                          onTap: () => _editMedicine(medicine),
                          onDelete: () => _deleteMedicine(medicine),
                          onToggleTaken: () => _toggleTaken(medicine),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addMedicine,
        backgroundColor: Colors.deepPurple,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'add a new medication',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

