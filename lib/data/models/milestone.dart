import 'package:hive/hive.dart';

@HiveType(typeId: 4)
class Milestone {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  DateTime date;

  @HiveField(4)
  String type; // 'auto' or 'custom'

  Milestone({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.type,
  });

  bool get isAuto => type == 'auto';
  bool get isCustom => type == 'custom';
}

