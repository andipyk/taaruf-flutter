import 'package:hive/hive.dart';
import 'answer.dart';

@HiveType(typeId: 2)
class Question {
  @HiveField(0)
  String id;

  @HiveField(1)
  String createdBy;

  @HiveField(2)
  String questionText;

  @HiveField(3)
  String? category;

  @HiveField(4)
  DateTime createdAt;

  @HiveField(5)
  List<Answer> answers;

  Question({
    required this.id,
    required this.createdBy,
    required this.questionText,
    this.category,
    required this.createdAt,
    this.answers = const [],
  });

  Answer? getAnswerBy(String userId) {
    try {
      return answers.firstWhere((answer) => answer.answeredBy == userId);
    } catch (e) {
      return null;
    }
  }

  bool hasAnswerFrom(String userId) {
    return getAnswerBy(userId) != null;
  }

  bool isAnsweredByBoth(String person1Id, String person2Id) {
    return hasAnswerFrom(person1Id) && hasAnswerFrom(person2Id);
  }
}

