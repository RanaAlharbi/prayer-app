import 'package:equatable/equatable.dart';
import '../../../../core/constants/app_constants.dart';

class PrayerRecordEntity extends Equatable {
  final String date; // 'yyyy-MM-dd'
  final String userId;
  final bool fajr;
  final bool dhuhr;
  final bool asr;
  final bool maghrib;
  final bool isha;

  const PrayerRecordEntity({
    required this.date,
    required this.userId,
    this.fajr = false,
    this.dhuhr = false,
    this.asr = false,
    this.maghrib = false,
    this.isha = false,
  });

  bool isCompleted(PrayerName prayer) {
    switch (prayer) {
      case PrayerName.fajr:
        return fajr;
      case PrayerName.dhuhr:
        return dhuhr;
      case PrayerName.asr:
        return asr;
      case PrayerName.maghrib:
        return maghrib;
      case PrayerName.isha:
        return isha;
    }
  }

  int get completedCount =>
      [fajr, dhuhr, asr, maghrib, isha].where((p) => p).length;

  PrayerRecordEntity copyWith({
    bool? fajr,
    bool? dhuhr,
    bool? asr,
    bool? maghrib,
    bool? isha,
  }) {
    return PrayerRecordEntity(
      date: date,
      userId: userId,
      fajr: fajr ?? this.fajr,
      dhuhr: dhuhr ?? this.dhuhr,
      asr: asr ?? this.asr,
      maghrib: maghrib ?? this.maghrib,
      isha: isha ?? this.isha,
    );
  }

  @override
  List<Object> get props => [date, userId, fajr, dhuhr, asr, maghrib, isha];
}
