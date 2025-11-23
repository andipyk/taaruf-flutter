class AppConstants {
  // App Info
  static const String appName = 'Taaruf Mandiri';
  static const String appVersion = '1.0.0';
  
  // User Roles
  static const String person1Id = 'person1';
  static const String person2Id = 'person2';
  
  // Invite Code
  static const int inviteCodeLength = 8;
  static const String inviteCodeChars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  
  // Storage Keys
  static const String pairingInfoKey = 'pairing_info';
  static const String currentUserIdKey = 'current_user_id';
  static const String themePreferenceKey = 'theme_preference';
  static const String questionsBoxName = 'questions';
  static const String topicsBoxName = 'topics';
  static const String milestonesBoxName = 'milestones';
  static const String decisionsBoxName = 'decisions';
  
  // Theme Settings
  static const String defaultTheme = 'ocean';
  
  // Predefined Topics (Auto-created on first use)
  static const List<String> predefinedTopics = [
    'Agama & Ibadah',
    'Keluarga & Latar Belakang',
    'Masa Depan & Tujuan',
  ];
  
  // Recommended Topics (Can be added by user)
  // Map format: {title: description}
  static const Map<String, String> recommendedTopics = {
    'Karir & Finansial': 'Rencana karir, target finansial, pengelolaan keuangan keluarga',
    'Lifestyle & Hobi': 'Kebiasaan sehari-hari, hobi dan minat, waktu luang bersama',
    'Nilai & Prinsip Hidup': 'Prinsip hidup, prioritas dalam hidup, pandangan terhadap nilai-nilai penting',
    'Komunikasi & Konflik': 'Gaya komunikasi, cara menyelesaikan konflik, ekspresi perasaan',
    'Kesehatan & Kebugaran': 'Pola hidup sehat, olahraga, kebiasaan makan dan kesehatan',
  };
  
  // Recommended Milestones (Can be added by user)
  // Map format: {title: description}
  static const Map<String, String> recommendedMilestones = {
    'Pertemuan Pertama': 'Bertemu tatap muka untuk pertama kalinya',
    'Bertemu Keluarga': 'Memperkenalkan ke keluarga masing-masing',
    'Diskusi Serius Pertama': 'Membahas hal-hal serius tentang masa depan',
    'Keputusan Melanjutkan': 'Sepakat untuk melanjutkan proses taaruf',
    'Khitbah': 'Lamaran resmi dari keluarga',
  };
  
  // Recommended Questions by Category
  static const Map<String, List<String>> recommendedQuestionsByCategory = {
    'Agama': [
      'Bagaimana pandangan Anda tentang peran agama dalam rumah tangga?',
      'Aktivitas ibadah apa yang ingin kita lakukan bersama sebagai keluarga?',
      'Bagaimana Anda memandang pentingnya pendidikan agama untuk anak?',
    ],
    'Keluarga': [
      'Bagaimana hubungan Anda dengan keluarga besar?',
      'Apa harapan Anda tentang keterlibatan keluarga dalam kehidupan rumah tangga kita?',
      'Bagaimana tradisi keluarga yang penting untuk Anda pertahankan?',
    ],
    'Karir': [
      'Apa rencana karir Anda dalam 5-10 tahun ke depan?',
      'Bagaimana Anda menyeimbangkan karir dan kehidupan keluarga?',
      'Apakah Anda terbuka jika pasangan memiliki karir yang lebih sukses?',
    ],
    'Lifestyle': [
      'Bagaimana Anda menghabiskan waktu luang?',
      'Apa hobi yang ingin kita lakukan bersama?',
      'Bagaimana gaya hidup sehari-hari yang Anda inginkan?',
    ],
    'Nilai': [
      'Apa nilai-nilai penting yang harus ada dalam keluarga kita?',
      'Bagaimana Anda mendefinisikan keberhasilan dalam hidup?',
      'Apa yang tidak bisa Anda kompromi dalam kehidupan?',
    ],
    'Komunikasi': [
      'Bagaimana cara Anda mengekspresikan perasaan atau ketidaknyamanan?',
      'Apa yang Anda harapkan saat ada perbedaan pendapat?',
      'Bagaimana Anda mengatasi stres atau tekanan?',
    ],
    'Masa Depan': [
      'Di mana Anda ingin tinggal dalam jangka panjang?',
      'Berapa anak yang Anda inginkan dan kapan?',
      'Apa impian atau tujuan hidup terbesar Anda?',
    ],
  };
  
  // Question Categories
  static const List<String> questionCategories = [
    'Agama',
    'Keluarga',
    'Karir',
    'Lifestyle',
    'Nilai',
    'Komunikasi',
    'Masa Depan',
    'Lainnya',
  ];
  
  // Milestone Types
  static const String milestoneTypeAuto = 'auto';
  static const String milestoneTypeCustom = 'custom';
  
  // Decision Status
  static const String decisionInProgress = 'inProgress';
  static const String decisionContinue = 'continue';
  static const String decisionStop = 'stop';
  
  static const List<String> decisionStatuses = [
    decisionInProgress,
    decisionContinue,
    decisionStop,
  ];
}

