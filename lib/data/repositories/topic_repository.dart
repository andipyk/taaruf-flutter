import 'package:hive/hive.dart';
import '../models/topic.dart';
import '../local_storage/hive_service.dart';

class TopicRepository {
  final Box<Topic> _box = HiveService.topicsBox;
  
  List<Topic> getAllTopics() {
    return _box.values.toList()
      ..sort((a, b) {
        // Predefined topics first, then custom
        if (a.isPredefined && !b.isPredefined) return -1;
        if (!a.isPredefined && b.isPredefined) return 1;
        // Then by discussed status
        if (!a.isDiscussed && b.isDiscussed) return -1;
        if (a.isDiscussed && !b.isDiscussed) return 1;
        return 0;
      });
  }
  
  List<Topic> getPredefinedTopics() {
    return _box.values.where((t) => t.isPredefined).toList();
  }
  
  List<Topic> getCustomTopics() {
    return _box.values.where((t) => !t.isPredefined).toList();
  }
  
  Topic? getTopicById(String id) {
    return _box.get(id);
  }
  
  Future<void> saveTopic(Topic topic) async {
    await _box.put(topic.id, topic);
  }
  
  Future<void> deleteTopic(String id) async {
    await _box.delete(id);
  }
  
  Future<void> markAsDiscussed(String id, String notes) async {
    final topic = _box.get(id);
    if (topic != null) {
      topic.isDiscussed = true;
      topic.discussionNotes = notes;
      topic.discussedAt = DateTime.now();
      await _box.put(topic.id, topic);
    }
  }
  
  Future<void> markAsPending(String id) async {
    final topic = _box.get(id);
    if (topic != null) {
      topic.isDiscussed = false;
      topic.discussionNotes = null;
      topic.discussedAt = null;
      await _box.put(topic.id, topic);
    }
  }
}

