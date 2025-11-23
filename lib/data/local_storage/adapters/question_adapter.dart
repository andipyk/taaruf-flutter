import 'package:hive/hive.dart';
import '../../models/question.dart';
import '../../models/answer.dart';
import 'answer_adapter.dart';

class QuestionAdapter extends TypeAdapter<Question> {
  @override
  final int typeId = 2;

  @override
  Question read(BinaryReader reader) {
    final answerAdapter = AnswerAdapter();
    final id = reader.readString();
    final createdBy = reader.readString();
    final questionText = reader.readString();
    final hasCategory = reader.readBool();
    final category = hasCategory ? reader.readString() : null;
    final createdAt = DateTime.parse(reader.readString());
    final answersCount = reader.readInt();
    final answers = <Answer>[];
    for (int i = 0; i < answersCount; i++) {
      answers.add(answerAdapter.read(reader));
    }
    return Question(
      id: id,
      createdBy: createdBy,
      questionText: questionText,
      category: category,
      createdAt: createdAt,
      answers: answers,
    );
  }

  @override
  void write(BinaryWriter writer, Question obj) {
    final answerAdapter = AnswerAdapter();
    writer.writeString(obj.id);
    writer.writeString(obj.createdBy);
    writer.writeString(obj.questionText);
    writer.writeBool(obj.category != null);
    if (obj.category != null) {
      writer.writeString(obj.category!);
    }
    writer.writeString(obj.createdAt.toIso8601String());
    writer.writeInt(obj.answers.length);
    for (final answer in obj.answers) {
      answerAdapter.write(writer, answer);
    }
  }
}

