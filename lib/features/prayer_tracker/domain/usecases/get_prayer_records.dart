import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/prayer_record_entity.dart';
import '../repositories/prayer_tracker_repository.dart';

class GetPrayerRecords implements UseCase<PrayerRecordEntity, GetPrayerRecordsParams> {
  final PrayerTrackerRepository repository;
  GetPrayerRecords(this.repository);

  @override
  Future<Either<Failure, PrayerRecordEntity>> call(GetPrayerRecordsParams params) {
    return repository.getRecord(params.date, params.userId);
  }
}

class GetPrayerRecordsParams extends Equatable {
  final String date;
  final String userId;
  const GetPrayerRecordsParams({required this.date, required this.userId});

  @override
  List<Object> get props => [date, userId];
}
