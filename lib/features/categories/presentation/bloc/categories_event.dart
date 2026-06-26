import 'package:equatable/equatable.dart';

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
  const CategoryDetailLoadRequested(this.categoryId, {this.silent = false});

  final int categoryId;
  final bool silent;

  @override
  List<Object?> get props => [categoryId, silent];
}
