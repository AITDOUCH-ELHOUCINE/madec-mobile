import 'package:flutter/foundation.dart';
import 'package:my_madec/features/cart/domain/entities/cart_item_entity.dart';
import 'package:my_madec/features/products/domain/entities/product_entity.dart';

class CartRepository extends ChangeNotifier {
  final List<CartItemEntity> _items = [];

  List<CartItemEntity> get items => List.unmodifiable(_items);
  double get total => _items.fold(0, (sum, item) => sum + item.lineTotal);
  int get totalQuantity => _items.fold(0, (sum, item) => sum + item.quantity);

  void addProduct(ProductEntity product, {int quantity = 1}) {
    final existing =
        _items.where((i) => i.productCode == product.productCode).firstOrNull;
    if (existing != null) {
      existing.quantity += quantity;
    } else {
      _items.add(
        CartItemEntity(
          productId: product.id,
          productCode: product.productCode,
          title: product.name,
          brand: product.brand,
          contenance: product.contenance,
          unitPrice: product.price,
          imagePath: product.imagePath,
          quantity: quantity,
        ),
      );
    }
    notifyListeners();
  }

  void updateQuantity(String productCode, int quantity) {
    final item = _items.where((i) => i.productCode == productCode).firstOrNull;
    if (item == null) return;
    if (quantity <= 0) {
      _items.remove(item);
    } else {
      item.quantity = quantity;
    }
    notifyListeners();
  }

  void removeItem(String productCode) {
    _items.removeWhere((i) => i.productCode == productCode);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
