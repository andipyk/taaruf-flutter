import 'package:hive/hive.dart';
import '../models/decision.dart';
import '../local_storage/hive_service.dart';

class DecisionRepository {
  final Box<Decision> _box = HiveService.decisionsBox;
  
  Decision? getDecisionByUser(String userId) {
    return _box.get(userId);
  }
  
  Future<void> saveDecision(Decision decision) async {
    await _box.put(decision.userId, decision);
  }
  
  Future<void> deleteDecision(String userId) async {
    await _box.delete(userId);
  }
}

