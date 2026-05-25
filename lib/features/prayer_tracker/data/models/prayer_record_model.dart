import '../../domain/entities/prayer_record_entity.dart';

class PrayerRecordModel extends PrayerRecordEntity {
  const PrayerRecordModel({
    required super.date,
    required super.userId,
    super.fajr,
    super.dhuhr,
    super.asr,
    super.maghrib,
    super.isha,
  });

  factory PrayerRecordModel.fromFirestore(Map<String, dynamic> data, String date, String userId) {
    return PrayerRecordModel(
      date: date,
      userId: userId,
      fajr: data['fajr'] as bool? ?? false,
      dhuhr: data['dhuhr'] as bool? ?? false,
      asr: data['asr'] as bool? ?? false,
      maghrib: data['maghrib'] as bool? ?? false,
      isha: data['isha'] as bool? ?? false,
    );
  }

  factory PrayerRecordModel.empty(String date, String userId) {
    return PrayerRecordModel(date: date, userId: userId);
  }

  Map<String, dynamic> toFirestore() {
    return {
      'fajr': fajr,
      'dhuhr': dhuhr,
      'asr': asr,
      'maghrib': maghrib,
      'isha': isha,
      'updatedAt': DateTime.now().toIso8601String(),
    };
  }
}
