import 'package:dio/dio.dart';
import 'package:my_madec/core/constants/api_endpoints.dart';
import 'package:my_madec/features/payments/domain/entities/saved_card_entity.dart';

class CardsRemoteDataSource {
  const CardsRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<SavedCardEntity>> listCards() async {
    final response = await _dio.get(ApiEndpoints.cards);
    final rows = response.data;
    if (rows is! List) return [];
    return rows
        .whereType<Map>()
        .map((row) => _fromJson(Map<String, dynamic>.from(row)))
        .toList();
  }

  Future<SavedCardEntity> createCard({
    required String label,
    required String last4,
    required CardBrand brand,
    int? expiryMonth,
    int? expiryYear,
    bool isDefault = true,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.cards,
      data: {
        'label': label,
        'last4': last4,
        'brand': _brandToApi(brand),
        if (expiryMonth != null) 'expiry_month': expiryMonth,
        if (expiryYear != null) 'expiry_year': expiryYear,
        'is_default': isDefault,
      },
    );
    return _fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  Future<void> deleteCard(String id) async {
    await _dio.delete('${ApiEndpoints.cards}/$id');
  }

  Future<void> setDefaultCard(String id) async {
    await _dio.put('${ApiEndpoints.cards}/$id/default');
  }

  SavedCardEntity _fromJson(Map<String, dynamic> json) {
    final brandRaw = (json['brand'] as String? ?? '').toLowerCase();
    CardBrand brand;
    switch (brandRaw) {
      case 'visa':
        brand = CardBrand.visa;
      case 'mastercard':
        brand = CardBrand.mastercard;
      case 'amex':
      case 'american_express':
        brand = CardBrand.amex;
      default:
        brand = CardBrand.other;
    }

    return SavedCardEntity(
      id: json['id'].toString(),
      label: json['label'] as String? ?? 'Carte',
      last4: json['last4'] as String? ?? '0000',
      brand: brand,
      isSelected: json['is_default'] as bool? ?? false,
    );
  }

  String _brandToApi(CardBrand brand) {
    switch (brand) {
      case CardBrand.visa:
        return 'visa';
      case CardBrand.mastercard:
        return 'mastercard';
      case CardBrand.amex:
        return 'amex';
      case CardBrand.other:
        return 'other';
    }
  }
}
