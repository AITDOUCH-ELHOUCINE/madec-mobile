/// How to interpret a catalog node id.
///
/// Backend root and sous-category IDs can collide (e.g. root Poissonnerie=7
/// and Epicerie > Conserves=7). Navigation from the catalogue grid / top
/// filter always opens a [root]. Sous-categories stay as in-page tabs.
enum CatalogScope {
  /// Top-level category (Epicerie, Poissonnerie, …).
  root,

  /// Nested sous-catégorie under a known root.
  sous,
}
