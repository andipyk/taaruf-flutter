import 'package:hive/hive.dart';
import '../../models/pairing_info.dart';

class PairingInfoAdapter extends TypeAdapter<PairingInfo> {
  @override
  final int typeId = 0;

  @override
  PairingInfo read(BinaryReader reader) {
    return PairingInfo(
      inviteCode: reader.readString(),
      person1Id: reader.readString(),
      person2Id: reader.readString(),
      pairedAt: DateTime.parse(reader.readString()),
      isActive: reader.readBool(),
    );
  }

  @override
  void write(BinaryWriter writer, PairingInfo obj) {
    writer.writeString(obj.inviteCode);
    writer.writeString(obj.person1Id);
    writer.writeString(obj.person2Id);
    writer.writeString(obj.pairedAt.toIso8601String());
    writer.writeBool(obj.isActive);
  }
}


