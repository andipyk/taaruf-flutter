import 'package:hive/hive.dart';
import '../../models/topic.dart';

class TopicAdapter extends TypeAdapter<Topic> {
  @override
  final int typeId = 3;

  @override
  Topic read(BinaryReader reader) {
    return Topic(
      id: reader.readString(),
      title: reader.readString(),
      description: reader.readBool() ? reader.readString() : null,
      isPredefined: reader.readBool(),
      isDiscussed: reader.readBool(),
      discussionNotes: reader.readBool() ? reader.readString() : null,
      discussedAt: reader.readBool() ? DateTime.parse(reader.readString()) : null,
    );
  }

  @override
  void write(BinaryWriter writer, Topic obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.title);
    writer.writeBool(obj.description != null);
    if (obj.description != null) {
      writer.writeString(obj.description!);
    }
    writer.writeBool(obj.isPredefined);
    writer.writeBool(obj.isDiscussed);
    writer.writeBool(obj.discussionNotes != null);
    if (obj.discussionNotes != null) {
      writer.writeString(obj.discussionNotes!);
    }
    writer.writeBool(obj.discussedAt != null);
    if (obj.discussedAt != null) {
      writer.writeString(obj.discussedAt!.toIso8601String());
    }
  }
}


