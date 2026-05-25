import 'package:equatable/equatable.dart';
import '../../domain/entities/dua_entity.dart';

abstract class DuasState extends Equatable {
  const DuasState();
  @override
  List<Object?> get props => [];
}

class DuasInitial extends DuasState {}

class DuasLoading extends DuasState {}

class DuasCategoriesLoaded extends DuasState {
  final List<String> categories;
  const DuasCategoriesLoaded(this.categories);
  @override
  List<Object> get props => [categories];
}

class DuasLoaded extends DuasState {
  final List<DuaEntity> duas;
  final String category;
  const DuasLoaded({required this.duas, required this.category});
  @override
  List<Object> get props => [duas, category];
}

class DuasError extends DuasState {
  final String message;
  const DuasError(this.message);
  @override
  List<Object> get props => [message];
}
