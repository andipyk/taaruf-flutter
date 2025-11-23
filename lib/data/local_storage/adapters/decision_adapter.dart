import 'package:hive/hive.dart';
import '../../models/decision.dart';

class DecisionAdapter extends TypeAdapter<Decision> {
  @override
  final int typeId = 5;

  @override
  Decision read(BinaryReader reader) {
    return Decision(
      userId: reader.readString(),
      status: reader.readString(),
      notes: reader.readBool() ? reader.readString() : null,
      updatedAt: DateTime.parse(reader.readString()),
    );
  }

  @override
  void write(BinaryWriter writer, Decision obj) {
    writer.writeString(obj.userId);
    writer.writeString(obj.status);
    writer.writeBool(obj.notes != null);
    if (obj.notes != null) {
      writer.writeString(obj.notes!);
    }
    writer.writeString(obj.updatedAt.toIso8601String());
  }
}


