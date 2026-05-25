import 'package:fpdart/fpdart.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/prayer_record_entity.dart';
import '../../domain/repositories/prayer_tracker_repository.dart';
import '../datasources/prayer_tracker_remote_datasource.dart';

class PrayerTrackerRepositoryImpl implements PrayerTrackerRepository {
  final PrayerTrackerRemoteDataSource remoteDataSource;
  PrayerTrackerRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, PrayerRecordEntity>> getRecord(String date, String userId) async {
    try {
      final record = await remoteDataSource.getRecord(date, userId);
      return right(record);
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> togglePrayer({
    required String date,
    required String userId,
    required PrayerName prayer,
    required bool completed,
  }) async {
    try {
      await remoteDataSource.togglePrayer(
        date: date,
        userId: userId,
        prayer: prayer,
        completed: completed,
      );
      return right(null);
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }
}
