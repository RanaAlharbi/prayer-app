import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/dua_entity.dart';
import '../repositories/duas_repository.dart';

class GetDuas implements UseCase<List<DuaEntity>, GetDuasParams> {
  final DuasRepository repository;
  GetDuas(this.repository);

  @override
  Future<Either<Failure, List<DuaEntity>>> call(GetDuasParams params) {
    return repository.getDuas(category: params.category);
  }
}

class GetDuasParams extends Equatable {
  final String? category;
  const GetDuasParams({this.category});

  @override
  List<Object?> get props => [category];
}
