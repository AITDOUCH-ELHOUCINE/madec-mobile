class ApiResponseParser {
  static Map<String, dynamic> unwrap(Map<String, dynamic> json) {
    if (json['data'] is Map<String, dynamic>) {
      return json['data'] as Map<String, dynamic>;
    }
    return json;
  }

  static List<Map<String, dynamic>> unwrapList(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is List) {
      return data.map((e) => e as Map<String, dynamic>).toList();
    }
    if (json['items'] is List) {
      return (json['items'] as List).map((e) => e as Map<String, dynamic>).toList();
    }
    return [];
  }
}
