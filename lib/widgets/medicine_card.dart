import 'package:flutter/material.dart';
import 'dart:io';
import '../models/medicine.dart';

class MedicineCard extends StatelessWidget {
  final Medicine medicine;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onToggleTaken;

  const MedicineCard({
    super.key,
    required this.medicine,
    required this.onTap,
    required this.onDelete,
    required this.onToggleTaken,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // صورة أو أيقونة الدواء
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: medicine.isTaken
                      ? Colors.grey.shade300
                      : Colors.deepPurple.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: medicine.imagePath != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          File(medicine.imagePath!),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              _buildDefaultIcon(),
                        ),
                      )
                    : _buildDefaultIcon(),
              ),
              const SizedBox(width: 16),
              // معلومات الدواء
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            medicine.name,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              decoration: medicine.isTaken
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: medicine.isTaken
                                  ? Colors.grey
                                  : Colors.black87,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            medicine.isTaken
                                ? Icons.check_circle
                                : Icons.circle_outlined,
                            color: medicine.isTaken
                                ? Colors.green
                                : Colors.grey,
                          ),
                          onPressed: onToggleTaken,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.person,
                          size: 16,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          medicine.doctorName,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 16,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          medicine.time,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.deepPurple,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // زر الحذف
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDefaultIcon() {
    return Center(
      child: Icon(
        Icons.medication_liquid,
        size: 35,
        color: medicine.isTaken
            ? Colors.grey.shade500
            : Colors.deepPurple.shade400,
      ),
    );
  }
}

