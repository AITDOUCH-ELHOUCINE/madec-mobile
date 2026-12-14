class MockProduct {
  const MockProduct({
    required this.id,
    required this.productCode,
    required this.title,
    required this.brand,
    required this.price,
    required this.contenance,
    required this.subcategoryId,
    required this.image,
    this.discountRate = 0,
    this.basePrice,
    this.description,
  });

  final String? description;
  final int id;
  final String productCode;
  final String title;
  final String brand;
  final double price;
  final String contenance;
  final int subcategoryId;
  final String image;
  final double discountRate;
  final double? basePrice;

  factory MockProduct.fromJson(Map<String, dynamic> json) => MockProduct(
        id: json['id'] as int,
        productCode: json['product_code'] as String? ?? '${json['id']}',
        title: json['title'] as String,
        brand: json['brand'] as String,
        price: (json['price'] as num).toDouble(),
        contenance: json['contenance'] as String,
        subcategoryId: json['subcategory_id'] as int? ?? 0,
        image: json['image'] as String? ?? '',
        discountRate: (json['discount_rate'] as num?)?.toDouble() ?? 0,
        basePrice: (json['base_price'] as num?)?.toDouble(),
      );
}

class MockCategory {
  const MockCategory({
    required this.id,
    required this.name,
    required this.image,
    this.parentId,
    this.brands = const [],
    this.types = const [],
  });

  final int id;
  final String name;
  final String image;
  final int? parentId;
  final List<String> brands;
  final List<String> types;

  factory MockCategory.fromJson(Map<String, dynamic> json) => MockCategory(
        id: json['id'] as int,
        name: json['name'] as String,
        image: json['image'] as String? ?? '',
        parentId: json['parent_id'] as int?,
        brands: (json['brands'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
        types: (json['types'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      );
}

class MockPromotion {
  const MockPromotion({
    required this.id,
    required this.title,
    required this.description,
    required this.discount,
  });

  final int id;
  final String title;
  final String description;
  final int discount;

  factory MockPromotion.fromJson(Map<String, dynamic> json) => MockPromotion(
        id: json['id'] as int,
        title: json['title'] as String,
        description: json['description'] as String,
        discount: json['discount'] as int,
      );
}

class MockOrder {
  const MockOrder({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.total,
  });

  final int id;
  final String orderNumber;
  final String status;
  final double total;

  factory MockOrder.fromJson(Map<String, dynamic> json) => MockOrder(
        id: json['id'] as int,
        orderNumber: json['orderNumber'] as String,
        status: json['status'] as String,
        total: (json['total'] as num).toDouble(),
      );
}

