import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/surah_entity.dart';
import '../repositories/quran_repository.dart';

class GetSurahs implements UseCase<List<SurahEntity>, NoParams> {
  final QuranRepository repository;
  GetSurahs(this.repository);

  @override
  Future<Either<Failure, List<SurahEntity>>> call(NoParams params) =>
      repository.getSurahs();
}
