import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_madec/core/l10n/app_strings.dart';
import 'package:my_madec/core/network/api_error_mapper.dart';
import 'package:my_madec/features/categories/domain/category_not_found_exception.dart';
import 'package:my_madec/features/categories/domain/repositories/categories_repository.dart';
import 'package:my_madec/features/categories/presentation/bloc/categories_event.dart';
import 'package:my_madec/features/categories/presentation/bloc/categories_state.dart';

class CategoriesBloc extends Bloc<CategoriesEvent, CategoriesState> {
  CategoriesBloc(this._repository) : super(const CategoriesState()) {
    on<CategoriesLoadRequested>(_onLoad);
    on<CategoryDetailLoadRequested>(_onDetail);
  }

  final CategoriesRepository _repository;

  Future<void> _onLoad(
    CategoriesLoadRequested event,
    Emitter<CategoriesState> emit,
  ) async {
    if (!event.silent) {
      emit(state.copyWith(isLoading: true, errorMessage: null));
    }
    try {
      final categories = await _repository.getCategories();
      emit(state.copyWith(isLoading: false, categories: categories));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: ApiErrorMapper.fromException(e),
      ));
    }
  }

  Future<void> _onDetail(
    CategoryDetailLoadRequested event,
    Emitter<CategoriesState> emit,
  ) async {
    if (!event.silent) {
      emit(state.copyWith(isLoading: true, errorMessage: null));
    }
    try {
      var next = state;
      if (state.categories.isEmpty) {
        final categories = await _repository.getCategories();
        next = state.copyWith(categories: categories);
        emit(next);
      }
      final result = await _repository.getCategoryDetail(event.categoryId);
      emit(
        next.copyWith(
          isLoading: false,
          errorMessage: null,
          selectedCategory: result.category,
          subcategories: result.subcategories,
          categoryProducts: result.products,
        ),
      );
    } on CategoryNotFoundException {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: AppStrings.I.get('category_not_found'),
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: ApiErrorMapper.fromException(e),
      ));
    }
  }
}
