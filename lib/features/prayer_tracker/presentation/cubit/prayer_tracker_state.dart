import 'package:equatable/equatable.dart';
import '../../domain/entities/prayer_record_entity.dart';

abstract class PrayerTrackerState extends Equatable {
  const PrayerTrackerState();
  @override
  List<Object?> get props => [];
}

class PrayerTrackerInitial extends PrayerTrackerState {}

class PrayerTrackerLoading extends PrayerTrackerState {}

class PrayerTrackerLoaded extends PrayerTrackerState {
  final PrayerRecordEntity record;
  const PrayerTrackerLoaded(this.record);
  @override
  List<Object> get props => [record];
}

class PrayerTrackerError extends PrayerTrackerState {
  final String message;
  const PrayerTrackerError(this.message);
  @override
  List<Object> get props => [message];
}
