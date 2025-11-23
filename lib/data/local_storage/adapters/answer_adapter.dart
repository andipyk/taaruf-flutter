import 'package:hive/hive.dart';
import '../../models/answer.dart';

class AnswerAdapter extends TypeAdapter<Answer> {
  @override
  final int typeId = 1;

  @override
  Answer read(BinaryReader reader) {
    return Answer(
      questionId: reader.readString(),
      answeredBy: reader.readString(),
      answerText: reader.readString(),
      answeredAt: DateTime.parse(reader.readString()),
    );
  }

  @override
  void write(BinaryWriter writer, Answer obj) {
    writer.writeString(obj.questionId);
    writer.writeString(obj.answeredBy);
    writer.writeString(obj.answerText);
    writer.writeString(obj.answeredAt.toIso8601String());
  }
}


