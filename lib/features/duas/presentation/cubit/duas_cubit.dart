import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_duas.dart';
import '../../domain/repositories/duas_repository.dart';
import 'duas_state.dart';

class DuasCubit extends Cubit<DuasState> {
  final GetDuas getDuas;
  final DuasRepository _repository;

  DuasCubit({required this.getDuas, required DuasRepository repository})
      : _repository = repository,
        super(DuasInitial());

  Future<void> loadCategories() async {
    emit(DuasLoading());
    final result = await _repository.getCategories();
    result.fold(
      (failure) => emit(DuasError(failure.message)),
      (categories) => emit(DuasCategoriesLoaded(categories)),
    );
  }

  Future<void> loadDuas(String category) async {
    emit(DuasLoading());
    final result = await getDuas(GetDuasParams(category: category));
    result.fold(
      (failure) => emit(DuasError(failure.message)),
      (duas) => emit(DuasLoaded(duas: duas, category: category)),
    );
  }
}
