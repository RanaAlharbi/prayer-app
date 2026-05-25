import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/usecases/get_prayer_records.dart';
import '../../domain/usecases/mark_prayer_completed.dart';
import 'prayer_tracker_state.dart';

class PrayerTrackerCubit extends Cubit<PrayerTrackerState> {
  final GetPrayerRecords getPrayerRecords;
  final MarkPrayerCompleted markPrayerCompleted;

  PrayerTrackerCubit({
    required this.getPrayerRecords,
    required this.markPrayerCompleted,
  }) : super(PrayerTrackerInitial());

  String _today() => DateFormat('yyyy-MM-dd').format(DateTime.now());

  Future<void> loadTodayRecord(String userId) async {
    emit(PrayerTrackerLoading());
    final result = await getPrayerRecords(
      GetPrayerRecordsParams(date: _today(), userId: userId),
    );
    result.fold(
      (failure) => emit(PrayerTrackerError(failure.message)),
      (record) => emit(PrayerTrackerLoaded(record)),
    );
  }

  Future<void> togglePrayer(String userId, PrayerName prayer) async {
    final current = state;
    if (current is! PrayerTrackerLoaded) return;

    final newCompleted = !current.record.isCompleted(prayer);

    // Optimistic update
    emit(PrayerTrackerLoaded(current.record.copyWith(
      fajr: prayer == PrayerName.fajr ? newCompleted : null,
      dhuhr: prayer == PrayerName.dhuhr ? newCompleted : null,
      asr: prayer == PrayerName.asr ? newCompleted : null,
      maghrib: prayer == PrayerName.maghrib ? newCompleted : null,
      isha: prayer == PrayerName.isha ? newCompleted : null,
    )));

    final result = await markPrayerCompleted(MarkPrayerCompletedParams(
      date: _today(),
      userId: userId,
      prayer: prayer,
      completed: newCompleted,
    ));

    result.fold(
      (failure) {
        // Revert on failure
        emit(PrayerTrackerLoaded(current.record));
        emit(PrayerTrackerError(failure.message));
      },
      (_) {},
    );
  }
}
