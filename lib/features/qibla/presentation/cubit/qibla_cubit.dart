import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_compass/flutter_compass.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/get_qibla_direction.dart';
import 'qibla_state.dart';

class QiblaCubit extends Cubit<QiblaState> {
  final GetQiblaDirection getQiblaDirection;
  StreamSubscription<CompassEvent>? _compassSub;

  QiblaCubit({required this.getQiblaDirection}) : super(QiblaInitial());

  Future<void> load() async {
    emit(QiblaLoading());
    final result = await getQiblaDirection(const NoParams());
    result.fold(
      (failure) => emit(QiblaError(failure.message)),
      (direction) {
        emit(QiblaLoaded(qiblaDirection: direction));
        _startCompass(direction);
      },
    );
  }

  void _startCompass(double qiblaDirection) {
    _compassSub?.cancel();
    _compassSub = FlutterCompass.events?.listen((event) {
      if (event.heading != null) {
        emit(QiblaLoaded(
          qiblaDirection: qiblaDirection,
          compassHeading: event.heading,
        ));
      }
    });
  }

  @override
  Future<void> close() {
    _compassSub?.cancel();
    return super.close();
  }
}
