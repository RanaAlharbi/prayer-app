import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/ayah_entity.dart';
import '../repositories/quran_repository.dart';

class GetSurahAyahs implements UseCase<List<AyahEntity>, GetSurahAyahsParams> {
  final QuranRepository repository;
  GetSurahAyahs(this.repository);

  @override
  Future<Either<Failure, List<AyahEntity>>> call(GetSurahAyahsParams params) =>
      repository.getSurahAyahs(params.surahNumber);
}

class GetSurahAyahsParams extends Equatable {
  final int surahNumber;
  const GetSurahAyahsParams(this.surahNumber);

  @override
  List<Object> get props => [surahNumber];
}
