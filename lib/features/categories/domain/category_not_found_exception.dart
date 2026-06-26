class CategoryNotFoundException implements Exception {
  const CategoryNotFoundException(this.categoryId);

  final int categoryId;

  @override
  String toString() => 'CategoryNotFoundException($categoryId)';
}
