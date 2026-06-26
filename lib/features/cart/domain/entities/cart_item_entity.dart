class CartItemEntity {
  CartItemEntity({
    required this.productId,
    required this.productCode,
    required this.title,
    required this.brand,
    required this.contenance,
    required this.unitPrice,
    this.imagePath,
    this.quantity = 1,
  });

  final int productId;
  final String productCode;
  final String title;
  final String brand;
  final String contenance;
  final String? imagePath;
  final double unitPrice;
  int quantity;

  double get lineTotal => unitPrice * quantity;

  Map<String, dynamic> toOrderLineJson() => {
        'product_code': productCode,
        'quantity': quantity,
      };
}
