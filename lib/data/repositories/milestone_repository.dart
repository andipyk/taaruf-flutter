import 'package:hive/hive.dart';
import '../models/milestone.dart';
import '../local_storage/hive_service.dart';

class MilestoneRepository {
  final Box<Milestone> _box = HiveService.milestonesBox;
  
  List<Milestone> getAllMilestones() {
    return _box.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }
  
  List<Milestone> getAutoMilestones() {
    return _box.values.where((m) => m.isAuto).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }
  
  List<Milestone> getCustomMilestones() {
    return _box.values.where((m) => m.isCustom).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }
  
  Milestone? getMilestoneById(String id) {
    return _box.get(id);
  }
  
  Future<void> saveMilestone(Milestone milestone) async {
    await _box.put(milestone.id, milestone);
  }
  
  Future<void> deleteMilestone(String id) async {
    await _box.delete(id);
  }
}

