/// Validates order identifiers from push notifications and deep links.
class OrderIdValidator {
  OrderIdValidator._();

  static int? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final trimmed = raw.trim();
    if (!RegExp(r'^\d{1,9}$').hasMatch(trimmed)) return null;
    final id = int.tryParse(trimmed);
    if (id == null || id <= 0) return null;
    return id;
  }
}
