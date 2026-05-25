import '../../domain/entities/ayah_entity.dart';

class AyahModel extends AyahEntity {
  const AyahModel({
    required super.number,
    required super.numberInSurah,
    required super.arabic,
    required super.translation,
  });

  factory AyahModel.fromEditions({
    required Map<String, dynamic> arabicJson,
    required Map<String, dynamic> translationJson,
  }) =>
      AyahModel(
        number: arabicJson['number'] as int,
        numberInSurah: arabicJson['numberInSurah'] as int,
        arabic: arabicJson['text'] as String,
        translation: translationJson['text'] as String,
      );
}
