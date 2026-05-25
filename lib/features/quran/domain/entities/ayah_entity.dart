import 'package:equatable/equatable.dart';

class AyahEntity extends Equatable {
  final int number;
  final int numberInSurah;
  final String arabic;
  final String translation;

  const AyahEntity({
    required this.number,
    required this.numberInSurah,
    required this.arabic,
    required this.translation,
  });

  @override
  List<Object> get props => [number];
}
