import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/prayer_times_entity.dart';

abstract class PrayerTimesRepository {
  Future<Either<Failure, PrayerTimesEntity>> getPrayerTimes({DateTime? date});
}
