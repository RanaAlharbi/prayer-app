import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/ayah_entity.dart';
import '../../domain/entities/surah_entity.dart';
import '../../domain/repositories/quran_repository.dart';
import '../datasources/quran_remote_datasource.dart';

class QuranRepositoryImpl implements QuranRepository {
  final QuranRemoteDataSource remoteDataSource;
  QuranRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<SurahEntity>>> getSurahs() async {
    try {
      final surahs = await remoteDataSource.getSurahs();
      return right(surahs);
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<AyahEntity>>> getSurahAyahs(int surahNumber) async {
    try {
      final ayahs = await remoteDataSource.getSurahAyahs(surahNumber);
      return right(ayahs);
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }
}
