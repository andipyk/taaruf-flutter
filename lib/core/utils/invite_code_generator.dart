import 'dart:math';
import '../constants/app_constants.dart';

class InviteCodeGenerator {
  static String generate() {
    final random = Random();
    final code = StringBuffer();
    
    for (int i = 0; i < AppConstants.inviteCodeLength; i++) {
      code.write(
        AppConstants.inviteCodeChars[
          random.nextInt(AppConstants.inviteCodeChars.length)
        ],
      );
    }
    
    return code.toString();
  }
  
  static bool isValid(String code) {
    if (code.length != AppConstants.inviteCodeLength) {
      return false;
    }
    
    for (int i = 0; i < code.length; i++) {
      if (!AppConstants.inviteCodeChars.contains(code[i].toUpperCase())) {
        return false;
      }
    }
    
    return true;
  }
}


