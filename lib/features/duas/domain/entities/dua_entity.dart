import 'package:equatable/equatable.dart';

class DuaEntity extends Equatable {
  final String id;
  final String category;
  final String categoryArabic;
  final String arabic;
  final String transliteration;
  final String translation;
  final String? source;
  final int order;

  const DuaEntity({
    required this.id,
    required this.category,
    required this.categoryArabic,
    required this.arabic,
    required this.transliteration,
    required this.translation,
    this.source,
    this.order = 0,
  });

  @override
  List<Object?> get props => [id, category, arabic];
}
