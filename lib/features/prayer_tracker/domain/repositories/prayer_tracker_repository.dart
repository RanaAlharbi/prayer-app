import 'package:fpdart/fpdart.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failures.dart';
import '../entities/prayer_record_entity.dart';

abstract class PrayerTrackerRepository {
  Future<Either<Failure, PrayerRecordEntity>> getRecord(String date, String userId);
  Future<Either<Failure, void>> togglePrayer({
    required String date,
    required String userId,
    required PrayerName prayer,
    required bool completed,
  });
}
