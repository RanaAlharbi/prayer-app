import 'package:adhan/adhan.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/prayer_times_entity.dart';
import '../../domain/repositories/prayer_times_repository.dart';
import '../datasources/location_datasource.dart';
import '../models/prayer_times_model.dart';

class PrayerTimesRepositoryImpl implements PrayerTimesRepository {
  final LocationDataSource locationDataSource;

  PrayerTimesRepositoryImpl({required this.locationDataSource});

  @override
  Future<Either<Failure, PrayerTimesEntity>> getPrayerTimes({DateTime? date}) async {
    try {
      final position = await locationDataSource.getCurrentPosition();
      final coordinates = Coordinates(position.latitude, position.longitude);
      final targetDate = date ?? DateTime.now();
      final dateComponents = DateComponents.from(targetDate);
      final params = CalculationMethod.karachi.getParameters();
      params.madhab = Madhab.hanafi;
      final prayerTimes = PrayerTimes(coordinates, dateComponents, params);

      return right(PrayerTimesModel(
        fajr: prayerTimes.fajr,
        sunrise: prayerTimes.sunrise,
        dhuhr: prayerTimes.dhuhr,
        asr: prayerTimes.asr,
        maghrib: prayerTimes.maghrib,
        isha: prayerTimes.isha,
        date: targetDate,
        latitude: position.latitude,
        longitude: position.longitude,
      ));
    } catch (e) {
      return left(LocationFailure(e.toString()));
    }
  }
}
