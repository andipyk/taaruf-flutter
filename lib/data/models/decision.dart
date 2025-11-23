import 'package:hive/hive.dart';

@HiveType(typeId: 5)
class Decision {
  @HiveField(0)
  String userId;

  @HiveField(1)
  String status; // 'inProgress', 'continue', 'stop'

  @HiveField(2)
  String? notes;

  @HiveField(3)
  DateTime updatedAt;

  Decision({
    required this.userId,
    required this.status,
    this.notes,
    required this.updatedAt,
  });

  bool get isInProgress => status == 'inProgress';
  bool get isContinue => status == 'continue';
  bool get isStop => status == 'stop';
}

