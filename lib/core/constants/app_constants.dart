class AppConstants {
  AppConstants._();

  // Prayer names
  static const List<String> prayerNames = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];
  static const List<String> prayerNamesArabic = ['الفجر', 'الظهر', 'العصر', 'المغرب', 'العشاء'];

  // Firestore collection paths
  static const String usersCollection = 'users';
  static const String prayerRecordsCollection = 'prayer_records';

  // SharedPreferences keys
  static const String keyCalculationMethod = 'calculation_method';
  static const String keyMadhab = 'madhab';

  // Default calculation method
  static const String defaultCalculationMethod = 'karachi';
  static const String defaultMadhab = 'hanafi';
}

enum PrayerName { fajr, dhuhr, asr, maghrib, isha }

extension PrayerNameExtension on PrayerName {
  String get displayName {
    switch (this) {
      case PrayerName.fajr:
        return 'Fajr';
      case PrayerName.dhuhr:
        return 'Dhuhr';
      case PrayerName.asr:
        return 'Asr';
      case PrayerName.maghrib:
        return 'Maghrib';
      case PrayerName.isha:
        return 'Isha';
    }
  }

  String get arabicName {
    switch (this) {
      case PrayerName.fajr:
        return 'الفجر';
      case PrayerName.dhuhr:
        return 'الظهر';
      case PrayerName.asr:
        return 'العصر';
      case PrayerName.maghrib:
        return 'المغرب';
      case PrayerName.isha:
        return 'العشاء';
    }
  }

  String get value => name;

  static PrayerName fromString(String value) {
    return PrayerName.values.firstWhere(
      (e) => e.name == value,
      orElse: () => PrayerName.fajr,
    );
  }
}
