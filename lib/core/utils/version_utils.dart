/// Semantic version comparison (major.minor.patch).
abstract final class VersionUtils {
  static List<int> parse(String version) {
    final core = version.trim().split('+').first.split('-').first;
    final parts = core.split('.');
    return [
      for (var i = 0; i < 3; i++)
        i < parts.length ? int.tryParse(parts[i]) ?? 0 : 0,
    ];
  }

  /// Negative if [a] < [b], zero if equal, positive if [a] > [b].
  static int compare(String a, String b) {
    final av = parse(a);
    final bv = parse(b);
    for (var i = 0; i < 3; i++) {
      final diff = av[i] - bv[i];
      if (diff != 0) return diff;
    }
    return 0;
  }

  static bool isBelow(String current, String target) =>
      compare(current, target) < 0;
}
