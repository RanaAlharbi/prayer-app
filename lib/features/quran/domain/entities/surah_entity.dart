import 'package:equatable/equatable.dart';

class SurahEntity extends Equatable {
  final int number;
  final String name;
  final String englishName;
  final String englishMeaning;
  final int numberOfAyahs;
  final String revelationType;

  const SurahEntity({
    required this.number,
    required this.name,
    required this.englishName,
    required this.englishMeaning,
    required this.numberOfAyahs,
    required this.revelationType,
  });

  @override
  List<Object> get props => [number];
}
