import 'package:shared_preferences/shared_preferences.dart';
import '../models/pairing_info.dart';
import '../../core/constants/app_constants.dart';
import 'dart:convert';

class PairingStorage {
  static const String _pairingInfoKey = AppConstants.pairingInfoKey;
  static const String _currentUserIdKey = AppConstants.currentUserIdKey;
  
  static Future<void> savePairingInfo(PairingInfo pairingInfo) async {
    final prefs = await SharedPreferences.getInstance();
    final json = {
      'inviteCode': pairingInfo.inviteCode,
      'person1Id': pairingInfo.person1Id,
      'person2Id': pairingInfo.person2Id,
      'pairedAt': pairingInfo.pairedAt.toIso8601String(),
      'isActive': pairingInfo.isActive,
    };
    await prefs.setString(_pairingInfoKey, jsonEncode(json));
  }
  
  static Future<PairingInfo?> getPairingInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_pairingInfoKey);
    if (jsonString == null) return null;
    
    final json = jsonDecode(jsonString) as Map<String, dynamic>;
    return PairingInfo(
      inviteCode: json['inviteCode'] as String,
      person1Id: json['person1Id'] as String,
      person2Id: json['person2Id'] as String,
      pairedAt: DateTime.parse(json['pairedAt'] as String),
      isActive: json['isActive'] as bool? ?? true,
    );
  }
  
  static Future<void> clearPairingInfo() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_pairingInfoKey);
  }
  
  static Future<void> saveCurrentUserId(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentUserIdKey, userId);
  }
  
  static Future<String?> getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserIdKey);
  }
  
  static Future<void> clearCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserIdKey);
  }
}


