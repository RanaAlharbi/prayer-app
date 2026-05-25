import '../../domain/entities/dua_entity.dart';

class DuaModel extends DuaEntity {
  const DuaModel({
    required super.id,
    required super.category,
    required super.categoryArabic,
    required super.arabic,
    required super.transliteration,
    required super.translation,
    super.source,
    super.order,
  });

  factory DuaModel.fromJson(Map<String, dynamic> json) {
    return DuaModel(
      id: json['id'] as String,
      category: json['category'] as String,
      categoryArabic: json['category_arabic'] as String? ?? '',
      arabic: json['arabic'] as String,
      transliteration: json['transliteration'] as String,
      translation: json['translation'] as String,
      source: json['source'] as String?,
      order: json['order'] as int? ?? 0,
    );
  }
}
