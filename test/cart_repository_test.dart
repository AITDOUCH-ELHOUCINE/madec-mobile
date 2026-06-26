import 'package:flutter_test/flutter_test.dart';
import 'package:my_madec/features/cart/domain/entities/cart_item_entity.dart';
import 'package:my_madec/features/cart/domain/repositories/cart_repository.dart';
import 'package:my_madec/features/products/domain/entities/product_entity.dart';

void main() {
  test('cart repository calculates totals and updates quantity', () {
    final repo = CartRepository();
    repo.addProduct(
      const ProductEntity(
        id: 1,
        productCode: 'P001',
        name: 'Test',
        gamme: 'Brand',
        unit: '100g',
        finalPrice: 10,
      ),
      quantity: 2,
    );

    expect(repo.total, 20);
    expect(repo.totalQuantity, 2);

    repo.updateQuantity('P001', 3);
    expect(repo.total, 30);

    repo.removeItem('P001');
    expect(repo.items, isEmpty);
  });

  test('cart item serializes order line payload', () {
    final item = CartItemEntity(
      productId: 5,
      productCode: 'P005',
      title: 'P',
      brand: 'B',
      contenance: '1L',
      unitPrice: 12.5,
      quantity: 2,
    );

    expect(item.lineTotal, 25);
    expect(item.toOrderLineJson(), {
      'product_code': 'P005',
      'quantity': 2,
    });
  });
}
