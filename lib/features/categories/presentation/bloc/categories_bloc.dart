import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_madec/core/l10n/app_strings.dart';
import 'package:my_madec/core/network/api_error_mapper.dart';
import 'package:my_madec/features/categories/domain/catalog_scope.dart';
import 'package:my_madec/features/categories/domain/category_not_found_exception.dart';
import 'package:my_madec/features/categories/domain/entities/category_entity.dart';
import 'package:my_madec/features/categories/domain/repositories/categories_repository.dart';
import 'package:my_madec/features/categories/presentation/bloc/categories_event.dart';
import 'package:my_madec/features/categories/presentation/bloc/categories_state.dart';

class CategoriesBloc extends Bloc<CategoriesEvent, CategoriesState> {
  CategoriesBloc(this._repository) : super(const CategoriesState()) {
    on<CategoriesLoadRequested>(_onLoad);
    on<CategoryDetailLoadRequested>(_onDetail);
  }

  final CategoriesRepository _repository;

  /// Last requested detail key — ignore stale responses when switching fast.
  String? _activeDetailKey;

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
    final requestKey =
        '${event.scope.name}:${event.parentRootId ?? ''}:${event.categoryId}';
    _activeDetailKey = requestKey;

    final optimistic = _categoryById(
      state.categories,
      event.categoryId,
      preferRoot: event.scope == CatalogScope.root,
    );

    if (!event.silent) {
      emit(state.copyWith(
        isLoading: true,
        errorMessage: null,
        selectedCategory: optimistic ?? state.selectedCategory,
        categoryProducts: const [],
        subcategories: optimistic != null && optimistic.isRoot
            ? state.categories
                .where((c) => c.parentId == optimistic.id)
                .toList()
            : const [],
      ));
    }
    try {
      var next = state;
      if (state.categories.isEmpty) {
        final categories = await _repository.getCategories();
        if (_activeDetailKey != requestKey) return;
        final optimisticAfter = _categoryById(
          categories,
          event.categoryId,
          preferRoot: event.scope == CatalogScope.root,
        );
        next = state.copyWith(
          categories: categories,
          selectedCategory: optimisticAfter ?? state.selectedCategory,
        );
        emit(next);
      }
      final result = await _repository.getCategoryDetail(
        event.categoryId,
        scope: event.scope,
        parentRootId: event.parentRootId,
      );
      if (_activeDetailKey != requestKey) return;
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
      if (_activeDetailKey != requestKey) return;
      emit(state.copyWith(
        isLoading: false,
        errorMessage: AppStrings.I.get('category_not_found'),
      ));
    } catch (e) {
      if (_activeDetailKey != requestKey) return;
      emit(state.copyWith(
        isLoading: false,
        errorMessage: ApiErrorMapper.fromException(e),
      ));
    }
  }

  CategoryEntity? _categoryById(
    List<CategoryEntity> categories,
    int id, {
    required bool preferRoot,
  }) {
    if (preferRoot) {
      for (final category in categories) {
        if (category.id == id && category.isRoot) return category;
      }
    }
    for (final category in categories) {
      if (category.id == id) {
        if (preferRoot && !category.isRoot) continue;
        return category;
      }
    }
    if (preferRoot) return null;
    for (final category in categories) {
      if (category.id == id) return category;
    }
    return null;
  }
}
