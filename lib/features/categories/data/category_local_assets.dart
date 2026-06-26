/// Fallback cover images for mobile categories when the API has no `image_path`.
abstract final class CategoryLocalAssets {
  static const _byName = {
    'biscuiterie, confiserie & snacks': 'biscuiterie_confiserie_snacks.png',
    'epicerie': 'epicerie.png',
    'boulangerie': 'boulangerie.png',
    'charcuterie': 'charcuterie.png',
    'fromagerie & cremerie': 'fromagerie_cremerie.png',
    'petit dejeuner': 'petit_dejeuner.png',
    'poissonnerie': 'poissonnerie.png',
    'entretien & nettoyage': 'entretien_nettoyage.png',
    'hygiene & beaute': 'hygiene_beaute.png',
    'monde du bebe': 'monde_du_bebe.png',
    'epicerie sucree': 'biscuiterie_confiserie_snacks.png',
    'epicerie salee': 'epicerie.png',
    'hygiene & entretien': 'entretien_nettoyage.png',
  };

  static String? assetForName(String name) {
    final key = _normalize(name);
    return _byName[key];
  }

  static String? resolveImage(String? apiImage, String name) {
    if (apiImage != null && apiImage.isNotEmpty) return apiImage;
    final asset = assetForName(name);
    if (asset == null) return null;
    return 'assets/images/$asset';
  }

  static String _normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll('é', 'e')
        .replaceAll('è', 'e')
        .replaceAll('ê', 'e')
        .replaceAll('à', 'a')
        .replaceAll('ù', 'u')
        .replaceAll('ô', 'o')
        .replaceAll('ï', 'i')
        .replaceAll('ç', 'c')
        .trim();
  }
}
