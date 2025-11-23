import 'package:hive/hive.dart';

@HiveType(typeId: 1)
class Answer {
  @HiveField(0)
  String questionId;

  @HiveField(1)
  String answeredBy;

  @HiveField(2)
  String answerText;

  @HiveField(3)
  DateTime answeredAt;

  Answer({
    required this.questionId,
    required this.answeredBy,
    required this.answerText,
    required this.answeredAt,
  });
}

