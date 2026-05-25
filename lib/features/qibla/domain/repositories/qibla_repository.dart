import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';

abstract class QiblaRepository {
  Future<Either<Failure, double>> getQiblaDirection();
}
