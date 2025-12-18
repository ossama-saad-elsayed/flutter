import 'package:hive/hive.dart';

part 'medicine.g.dart';

@HiveType(typeId: 0)
class Medicine extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String doctorName;

  @HiveField(3)
  String time; // Format: HH:mm

  @HiveField(4)
  String? imagePath;

  @HiveField(5)
  bool isTaken;

  @HiveField(6)
  DateTime createdAt;

  @HiveField(7)
  List<int> notificationIds; // IDs for scheduled notifications

  Medicine({
    required this.id,
    required this.name,
    required this.doctorName,
    required this.time,
    this.imagePath,
    this.isTaken = false,
    required this.createdAt,
    this.notificationIds = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'doctorName': doctorName,
      'time': time,
      'imagePath': imagePath,
      'isTaken': isTaken,
      'createdAt': createdAt.toIso8601String(),
      'notificationIds': notificationIds,
    };
  }

  factory Medicine.fromJson(Map<String, dynamic> json) {
    return Medicine(
      id: json['id'],
      name: json['name'],
      doctorName: json['doctorName'],
      time: json['time'],
      imagePath: json['imagePath'],
      isTaken: json['isTaken'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      notificationIds: List<int>.from(json['notificationIds'] ?? []),
    );
  }
}

