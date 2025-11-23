import 'package:hive/hive.dart';

@HiveType(typeId: 0)
class PairingInfo {
  @HiveField(0)
  String inviteCode;

  @HiveField(1)
  String person1Id;

  @HiveField(2)
  String person2Id;

  @HiveField(3)
  DateTime pairedAt;

  @HiveField(4)
  bool isActive;

  PairingInfo({
    required this.inviteCode,
    required this.person1Id,
    required this.person2Id,
    required this.pairedAt,
    this.isActive = true,
  });

  String getPartnerId(String currentUserId) {
    if (currentUserId == person1Id) {
      return person2Id;
    } else if (currentUserId == person2Id) {
      return person1Id;
    }
    return '';
  }

  bool isPaired() {
    return person1Id.isNotEmpty && person2Id.isNotEmpty && isActive;
  }
}

