import 'package:equatable/equatable.dart';
import 'package:my_madec/features/categories/domain/catalog_scope.dart';

abstract class CategoriesEvent extends Equatable {
  const CategoriesEvent();
  @override
  List<Object?> get props => [];
}

class CategoriesLoadRequested extends CategoriesEvent {
  const CategoriesLoadRequested({this.silent = false});

  final bool silent;

  @override
  List<Object?> get props => [silent];
}

class CategoryDetailLoadRequested extends CategoriesEvent {
  const CategoryDetailLoadRequested(
    this.categoryId, {
    this.scope = CatalogScope.root,
    this.parentRootId,
    this.silent = false,
  });

  final int categoryId;

  /// Root vs sous — required because backend IDs can collide.
  final CatalogScope scope;

  /// When [scope] is [CatalogScope.sous], optional parent root id.
  final int? parentRootId;
  final bool silent;

  @override
  List<Object?> get props => [categoryId, scope, parentRootId, silent];
}
