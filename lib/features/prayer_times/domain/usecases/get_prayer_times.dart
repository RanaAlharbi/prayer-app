import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/prayer_times_entity.dart';
import '../repositories/prayer_times_repository.dart';

class GetPrayerTimes implements UseCase<PrayerTimesEntity, GetPrayerTimesParams> {
  final PrayerTimesRepository repository;
  GetPrayerTimes(this.repository);

  @override
  Future<Either<Failure, PrayerTimesEntity>> call(GetPrayerTimesParams params) {
    return repository.getPrayerTimes(date: params.date);
  }
}

class GetPrayerTimesParams extends Equatable {
  final DateTime? date;
  const GetPrayerTimesParams({this.date});

  @override
  List<Object?> get props => [date];
}
