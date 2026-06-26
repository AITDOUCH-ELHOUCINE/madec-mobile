enum CardBrand { visa, mastercard, amex, other }

class SavedCardEntity {
  const SavedCardEntity({
    required this.id,
    required this.label,
    required this.last4,
    required this.brand,
    this.isSelected = false,
  });

  final String id;
  final String label;
  final String last4;
  final CardBrand brand;
  final bool isSelected;

  String get maskedNumber => 'xxxx xxxx xxxx $last4';

  SavedCardEntity copyWith({
    String? id,
    String? label,
    String? last4,
    CardBrand? brand,
    bool? isSelected,
  }) {
    return SavedCardEntity(
      id: id ?? this.id,
      label: label ?? this.label,
      last4: last4 ?? this.last4,
      brand: brand ?? this.brand,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}
