import 'package:hive/hive.dart';
import '../../models/milestone.dart';

class MilestoneAdapter extends TypeAdapter<Milestone> {
  @override
  final int typeId = 4;

  @override
  Milestone read(BinaryReader reader) {
    return Milestone(
      id: reader.readString(),
      title: reader.readString(),
      description: reader.readString(),
      date: DateTime.parse(reader.readString()),
      type: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, Milestone obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.title);
    writer.writeString(obj.description);
    writer.writeString(obj.date.toIso8601String());
    writer.writeString(obj.type);
  }
}


