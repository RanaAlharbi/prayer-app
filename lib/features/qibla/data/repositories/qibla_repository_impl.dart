import 'package:adhan/adhan.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../../prayer_times/data/datasources/location_datasource.dart';
import '../../domain/repositories/qibla_repository.dart';

class QiblaRepositoryImpl implements QiblaRepository {
  final LocationDataSource locationDataSource;
  QiblaRepositoryImpl({required this.locationDataSource});

  @override
  Future<Either<Failure, double>> getQiblaDirection() async {
    try {
      final position = await locationDataSource.getCurrentPosition();
      final coordinates = Coordinates(position.latitude, position.longitude);
      final qibla = Qibla(coordinates);
      return right(qibla.direction);
    } catch (e) {
      return left(LocationFailure(e.toString()));
    }
  }
}
