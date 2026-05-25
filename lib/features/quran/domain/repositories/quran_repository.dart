import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/ayah_entity.dart';
import '../entities/surah_entity.dart';

abstract class QuranRepository {
  Future<Either<Failure, List<SurahEntity>>> getSurahs();
  Future<Either<Failure, List<AyahEntity>>> getSurahAyahs(int surahNumber);
}
