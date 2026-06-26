import 'package:flutter_test/flutter_test.dart';
import 'package:my_madec/features/products/data/mappers/product_mapper.dart';

void main() {
  test('product mapper parses backend payload', () {
    final entity = ProductMapper.fromJson({
      'id': 12,
      'product_code': 'AMADA001',
      'name': 'Amada Mood',
      'gamme': 'AMADA',
      'unit': '135 g',
      'base_price': 75.95,
      'discount_rate': 10,
      'final_price': 68.35,
      'image_path': '/uploads/products/AMADA001.jpg',
      'is_active': true,
    });

    expect(entity.id, 12);
    expect(entity.productCode, 'AMADA001');
    expect(entity.name, 'Amada Mood');
    expect(entity.brand, 'AMADA');
    expect(entity.price, 68.35);
    expect(entity.contenance, '135 g');
  });
}
