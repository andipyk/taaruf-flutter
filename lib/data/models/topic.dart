import 'package:hive/hive.dart';

@HiveType(typeId: 3)
class Topic {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String? description;

  @HiveField(3)
  bool isPredefined;

  @HiveField(4)
  bool isDiscussed;

  @HiveField(5)
  String? discussionNotes;

  @HiveField(6)
  DateTime? discussedAt;

  Topic({
    required this.id,
    required this.title,
    this.description,
    this.isPredefined = false,
    this.isDiscussed = false,
    this.discussionNotes,
    this.discussedAt,
  });
}

