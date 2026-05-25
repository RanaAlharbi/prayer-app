import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_prayer_times.dart';
import 'prayer_times_state.dart';

class PrayerTimesCubit extends Cubit<PrayerTimesState> {
  final GetPrayerTimes getPrayerTimes;

  PrayerTimesCubit({required this.getPrayerTimes}) : super(PrayerTimesInitial());

  Future<void> load({DateTime? date}) async {
    emit(PrayerTimesLoading());
    try {
      final result = await getPrayerTimes(GetPrayerTimesParams(date: date))
          .timeout(
        const Duration(seconds: 20),
        onTimeout: () => throw Exception('Location timed out. Please try again.'),
      );
      result.fold(
        (failure) => emit(PrayerTimesError(failure.message)),
        (times) => emit(PrayerTimesLoaded(times)),
      );
    } catch (e) {
      emit(PrayerTimesError(e.toString()));
    }
  }
}
