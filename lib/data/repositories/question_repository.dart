import 'package:hive/hive.dart';
import '../models/question.dart';
import '../models/answer.dart';
import '../local_storage/hive_service.dart';

class QuestionRepository {
  final Box<Question> _box = HiveService.questionsBox;
  
  List<Question> getAllQuestions() {
    return _box.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
  
  List<Question> getQuestionsByCreator(String userId) {
    return _box.values
        .where((q) => q.createdBy == userId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
  
  Question? getQuestionById(String id) {
    return _box.get(id);
  }
  
  Future<void> saveQuestion(Question question) async {
    await _box.put(question.id, question);
  }
  
  Future<void> deleteQuestion(String id) async {
    await _box.delete(id);
  }
  
  Future<void> addAnswer(Answer answer) async {
    final question = _box.get(answer.questionId);
    if (question != null) {
      question.answers.add(answer);
      await _box.put(question.id, question);
    }
  }
  
  Future<void> updateAnswer(Answer answer) async {
    final question = _box.get(answer.questionId);
    if (question != null) {
      final index = question.answers.indexWhere(
        (a) => a.questionId == answer.questionId && a.answeredBy == answer.answeredBy,
      );
      if (index != -1) {
        question.answers[index] = answer;
        await _box.put(question.id, question);
      }
    }
  }
}

