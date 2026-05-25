import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/qibla_repository.dart';

class GetQiblaDirection implements UseCase<double, NoParams> {
  final QiblaRepository repository;
  GetQiblaDirection(this.repository);

  @override
  Future<Either<Failure, double>> call(NoParams params) {
    return repository.getQiblaDirection();
  }
}
