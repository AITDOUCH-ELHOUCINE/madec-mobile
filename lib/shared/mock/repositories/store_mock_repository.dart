import 'package:my_madec/features/cart/domain/entities/cart_item_entity.dart';
import 'package:my_madec/features/categories/domain/catalog_scope.dart';
import 'package:my_madec/features/categories/domain/entities/category_entity.dart';
import 'package:my_madec/features/home/domain/repositories/home_repository.dart';
import 'package:my_madec/features/orders/domain/entities/order_entity.dart';
import 'package:my_madec/features/products/domain/entities/product_entity.dart';
import 'package:my_madec/shared/mock/datasources/store_mock_datasource.dart';
import 'package:my_madec/shared/mock/models/store_mock_models.dart';

class StoreMockRepository {
  StoreMockRepository({StoreMockDataSource? dataSource})
      : _dataSource = dataSource ?? StoreMockDataSource();

  final StoreMockDataSource _dataSource;

  Future<List<CategoryEntity>> getCategories() async {
    final cats = await _dataSource.getCategories();
    return cats.map(_categoryFromMock).toList();
  }

  Future<({
    CategoryEntity category,
    List<CategoryEntity> subcategories,
    List<ProductEntity> products,
  })> getCategoryDetail(
    int id, {
    CatalogScope scope = CatalogScope.root,
    int? parentRootId,
  }) async {
    final cats = await _dataSource.getCategories();
    final products = await _dataSource.getProducts();
    final category = cats.firstWhere(
      (c) => c.id == id,
      orElse: () => cats.first,
    );
    final subcategories = cats
        .where((c) => c.parentId == category.id)
        .map(_categoryFromMock)
        .toList();
    final categoryProducts = products
        .where((p) => p.subcategoryId == category.id || subcategories.any((s) => s.id == p.subcategoryId))
        .map(_productFromMock)
        .toList();

    return (
      category: _categoryFromMock(category),
      subcategories: subcategories,
      products: categoryProducts.isEmpty
          ? products.take(8).map(_productFromMock).toList()
          : categoryProducts,
    );
  }

  Future<HomeData> loadHome() async {
    final results = await Future.wait([
      _dataSource.getProducts(),
      _dataSource.getCategories(),
      _dataSource.getOrders(),
    ]);
    final products = results[0] as List<MockProduct>;
    final categories = results[1] as List<MockCategory>;
    final orders = results[2] as List<MockOrder>;

    return HomeData(
      promotions: products.take(4).map(_productFromMock).toList(),
      liquidations: const [],
      newArrivals: products.take(6).map(_productFromMock).toList(),
      frequentPurchases: products.skip(2).take(4).map(_productFromMock).toList(),
      categories: categories.map(_categoryFromMock).toList(),
      recentOrders: orders.map(_orderFromMock).toList(),
    );
  }

  Future<List<OrderEntity>> getOrders() async {
    final orders = await _dataSource.getOrders();
    return orders.map(_orderFromMock).toList();
  }

  Future<List<ProductEntity>> searchProducts(String query) async {
    final products = await _dataSource.getProducts();
    final q = query.toLowerCase();
    return products
        .where(
          (p) =>
              p.title.toLowerCase().contains(q) ||
              p.brand.toLowerCase().contains(q),
        )
        .map(_productFromMock)
        .toList();
  }

  Future<OrderEntity> createOrder(
    List<CartItemEntity> items, {
    String? notes,
    String? paymentMode,
  }) async {
    final total = items.fold<double>(0, (sum, item) => sum + item.lineTotal);
    return OrderEntity(
      id: DateTime.now().millisecondsSinceEpoch,
      sorderCode: 'CMD-${DateTime.now().year}-${DateTime.now().millisecondsSinceEpoch % 10000}',
      status: 'En preparation',
      amount: total,
      dueamount: total,
      paymentMode: paymentMode ?? 'especes',
      notes: notes,
      createdAt: DateTime.now(),
    );
  }

  CategoryEntity _categoryFromMock(MockCategory c) => CategoryEntity(
        id: c.id,
        name: c.name,
        image: c.image.isEmpty ? null : c.image,
        parentId: c.parentId,
        brands: c.brands,
        types: c.types,
      );

  ProductEntity _productFromMock(MockProduct p) => ProductEntity(
        id: p.id,
        productCode: p.id.toString(),
        name: p.title,
        gamme: p.brand,
        unit: p.contenance,
        finalPrice: p.price,
        imagePath: p.image,
      );

  OrderEntity _orderFromMock(MockOrder o) => OrderEntity(
        id: o.id,
        sorderCode: o.orderNumber,
        status: o.status,
        amount: o.total,
        dueamount: o.total,
      );
}
