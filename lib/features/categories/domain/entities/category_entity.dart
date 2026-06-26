class CategoryEntity {
  const CategoryEntity({
    required this.id,
    required this.name,
    this.image,
    this.parentId,
    this.gamme,
    this.brands = const [],
    this.types = const [],
  });

  final int id;
  final String name;
  final String? image;
  final int? parentId;
  /// API gamme key when the category comes from the backend.
  final String? gamme;
  final List<String> brands;
  final List<String> types;

  bool get isRoot => parentId == null;
}
