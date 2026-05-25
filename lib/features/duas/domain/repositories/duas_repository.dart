import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/dua_entity.dart';

abstract class DuasRepository {
  Future<Either<Failure, List<DuaEntity>>> getDuas({String? category});
  Future<Either<Failure, List<String>>> getCategories();
}
