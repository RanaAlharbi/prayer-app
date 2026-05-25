import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/prayer_tracker_repository.dart';

class MarkPrayerCompleted implements UseCase<void, MarkPrayerCompletedParams> {
  final PrayerTrackerRepository repository;
  MarkPrayerCompleted(this.repository);

  @override
  Future<Either<Failure, void>> call(MarkPrayerCompletedParams params) {
    return repository.togglePrayer(
      date: params.date,
      userId: params.userId,
      prayer: params.prayer,
      completed: params.completed,
    );
  }
}

class MarkPrayerCompletedParams extends Equatable {
  final String date;
  final String userId;
  final PrayerName prayer;
  final bool completed;

  const MarkPrayerCompletedParams({
    required this.date,
    required this.userId,
    required this.prayer,
    required this.completed,
  });

  @override
  List<Object> get props => [date, userId, prayer, completed];
}
