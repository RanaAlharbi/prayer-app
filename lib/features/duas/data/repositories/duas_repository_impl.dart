import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/dua_entity.dart';
import '../../domain/repositories/duas_repository.dart';
import '../datasources/duas_local_datasource.dart';

class DuasRepositoryImpl implements DuasRepository {
  final DuasLocalDataSource localDataSource;
  DuasRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<DuaEntity>>> getDuas({String? category}) async {
    try {
      final duas = await localDataSource.getDuas(category: category);
      return right(duas);
    } catch (e) {
      return left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<String>>> getCategories() async {
    try {
      final categories = await localDataSource.getCategories();
      return right(categories);
    } catch (e) {
      return left(CacheFailure(e.toString()));
    }
  }
}
