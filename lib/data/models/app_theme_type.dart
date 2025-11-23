enum AppThemeType {
  ocean,  // Biru - untuk yang suka warna sejuk
  rose,   // Pink - untuk yang suka warna hangat
}

extension AppThemeTypeExtension on AppThemeType {
  String get name {
    switch (this) {
      case AppThemeType.ocean:
        return 'Ocean';
      case AppThemeType.rose:
        return 'Rose';
    }
  }

  String get description {
    switch (this) {
      case AppThemeType.ocean:
        return 'Warna sejuk yang menenangkan';
      case AppThemeType.rose:
        return 'Warna hangat yang ceria';
    }
  }

  String toJson() => name.toLowerCase();

  static AppThemeType fromJson(String json) {
    switch (json.toLowerCase()) {
      case 'ocean':
        return AppThemeType.ocean;
      case 'rose':
        return AppThemeType.rose;
      default:
        return AppThemeType.ocean;
    }
  }
}

