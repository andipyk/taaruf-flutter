import 'package:hive_flutter/hive_flutter.dart';
import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';
import '../models/question.dart';
import '../models/topic.dart';
import '../models/milestone.dart';
import '../models/decision.dart';
import 'adapters/pairing_info_adapter.dart';
import 'adapters/answer_adapter.dart';
import 'adapters/question_adapter.dart';
import 'adapters/topic_adapter.dart';
import 'adapters/milestone_adapter.dart';
import 'adapters/decision_adapter.dart';

class HiveService {
  static Future<void> init() async {
    await Hive.initFlutter();
    
    // Register adapters
    Hive.registerAdapter(PairingInfoAdapter());
    Hive.registerAdapter(AnswerAdapter());
    Hive.registerAdapter(QuestionAdapter());
    Hive.registerAdapter(TopicAdapter());
    Hive.registerAdapter(MilestoneAdapter());
    Hive.registerAdapter(DecisionAdapter());
    
    // Open boxes
    await Hive.openBox<Question>(AppConstants.questionsBoxName);
    await Hive.openBox<Topic>(AppConstants.topicsBoxName);
    await Hive.openBox<Milestone>(AppConstants.milestonesBoxName);
    await Hive.openBox<Decision>(AppConstants.decisionsBoxName);
  }
  
  static Box<Question> get questionsBox => 
      Hive.box<Question>(AppConstants.questionsBoxName);
  
  static Box<Topic> get topicsBox => 
      Hive.box<Topic>(AppConstants.topicsBoxName);
  
  static Box<Milestone> get milestonesBox => 
      Hive.box<Milestone>(AppConstants.milestonesBoxName);
  
  static Box<Decision> get decisionsBox => 
      Hive.box<Decision>(AppConstants.decisionsBoxName);
}

