import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/question_repository.dart';
import '../../data/repositories/topic_repository.dart';
import '../../data/repositories/milestone_repository.dart';
import '../../data/repositories/decision_repository.dart';
import '../../data/local_storage/pairing_storage.dart';
import '../../data/models/pairing_info.dart';

// Repositories
final questionRepositoryProvider = Provider<QuestionRepository>((ref) {
  return QuestionRepository();
});

final topicRepositoryProvider = Provider<TopicRepository>((ref) {
  return TopicRepository();
});

final milestoneRepositoryProvider = Provider<MilestoneRepository>((ref) {
  return MilestoneRepository();
});

final decisionRepositoryProvider = Provider<DecisionRepository>((ref) {
  return DecisionRepository();
});

// Pairing State
final pairingInfoProvider = FutureProvider<PairingInfo?>((ref) async {
  return await PairingStorage.getPairingInfo();
});

final currentUserIdProvider = FutureProvider<String?>((ref) async {
  return await PairingStorage.getCurrentUserId();
});


