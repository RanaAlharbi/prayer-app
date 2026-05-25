import 'package:equatable/equatable.dart';
import '../../../../core/constants/app_constants.dart';

class PrayerTimesEntity extends Equatable {
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;
  final DateTime date;
  final double latitude;
  final double longitude;
  final String cityName;

  const PrayerTimesEntity({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.date,
    required this.latitude,
    required this.longitude,
    this.cityName = '',
  });

  DateTime timeFor(PrayerName prayer) {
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

  PrayerName? get nextPrayer {
    final now = DateTime.now();
    if (now.isBefore(fajr)) return PrayerName.fajr;
    if (now.isBefore(dhuhr)) return PrayerName.dhuhr;
    if (now.isBefore(asr)) return PrayerName.asr;
    if (now.isBefore(maghrib)) return PrayerName.maghrib;
    if (now.isBefore(isha)) return PrayerName.isha;
    return null;
  }

  Duration? get timeUntilNextPrayer {
    final next = nextPrayer;
    if (next == null) return null;
    return timeFor(next).difference(DateTime.now());
  }

  @override
  List<Object?> get props => [fajr, dhuhr, asr, maghrib, isha, date];
}
