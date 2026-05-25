import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/surah_entity.dart';
import '../../domain/usecases/get_surah_ayahs.dart';
import '../../domain/usecases/get_surahs.dart';
import 'quran_state.dart';

class QuranCubit extends Cubit<QuranState> {
  final GetSurahs getSurahs;
  final GetSurahAyahs getSurahAyahs;

  List<SurahEntity>? _cachedSurahs;

  QuranCubit({required this.getSurahs, required this.getSurahAyahs})
      : super(QuranInitial());

  Future<void> loadSurahs() async {
    if (_cachedSurahs != null) {
      emit(QuranSurahsLoaded(_cachedSurahs!));
      return;
    }
    emit(QuranLoadingSurahs());
    final result = await getSurahs(NoParams());
    result.fold(
      (failure) => emit(QuranError(failure.message)),
      (surahs) {
        _cachedSurahs = surahs;
        emit(QuranSurahsLoaded(surahs));
      },
    );
  }

  Future<void> loadAyahs(SurahEntity surah) async {
    emit(QuranLoadingAyahs(surah));
    final result = await getSurahAyahs(GetSurahAyahsParams(surah.number));
    result.fold(
      (failure) => emit(QuranError(failure.message)),
      (ayahs) => emit(QuranAyahsLoaded(surah: surah, ayahs: ayahs)),
    );
  }

  void backToSurahList() {
    if (_cachedSurahs != null) {
      emit(QuranSurahsLoaded(_cachedSurahs!));
    } else {
      loadSurahs();
    }
  }
}
