import 'package:equatable/equatable.dart';
import '../../domain/entities/ayah_entity.dart';
import '../../domain/entities/surah_entity.dart';

abstract class QuranState extends Equatable {
  const QuranState();
}

class QuranInitial extends QuranState {
  @override List<Object> get props => [];
}

class QuranLoadingSurahs extends QuranState {
  @override List<Object> get props => [];
}

class QuranSurahsLoaded extends QuranState {
  final List<SurahEntity> surahs;
  const QuranSurahsLoaded(this.surahs);
  @override List<Object> get props => [surahs];
}

class QuranLoadingAyahs extends QuranState {
  final SurahEntity surah;
  const QuranLoadingAyahs(this.surah);
  @override List<Object> get props => [surah];
}

class QuranAyahsLoaded extends QuranState {
  final SurahEntity surah;
  final List<AyahEntity> ayahs;
  const QuranAyahsLoaded({required this.surah, required this.ayahs});
  @override List<Object> get props => [surah, ayahs];
}

class QuranError extends QuranState {
  final String message;
  const QuranError(this.message);
  @override List<Object> get props => [message];
}
