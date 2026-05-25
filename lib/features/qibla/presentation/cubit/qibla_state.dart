import 'package:equatable/equatable.dart';

abstract class QiblaState extends Equatable {
  const QiblaState();
  @override
  List<Object?> get props => [];
}

class QiblaInitial extends QiblaState {}

class QiblaLoading extends QiblaState {}

class QiblaLoaded extends QiblaState {
  final double qiblaDirection; // degrees from north to Mecca
  final double? compassHeading; // live device heading

  const QiblaLoaded({required this.qiblaDirection, this.compassHeading});

  double get needleAngle {
    if (compassHeading == null) return qiblaDirection;
    return (qiblaDirection - compassHeading! + 360) % 360;
  }

  @override
  List<Object?> get props => [qiblaDirection, compassHeading];
}

class QiblaError extends QiblaState {
  final String message;
  const QiblaError(this.message);
  @override
  List<Object> get props => [message];
}
