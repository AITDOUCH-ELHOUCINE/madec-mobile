import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:my_madec/shared/mock/models/store_mock_models.dart';

class StoreMockDataSource {
  Future<List<MockProduct>> getProducts() async {
    final raw = await rootBundle.loadString('assets/mock/products.json');
    final data = jsonDecode(raw) as List<dynamic>;
    return data
        .map((item) => MockProduct.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<MockCategory>> getCategories() async {
    final raw = await rootBundle.loadString('assets/mock/categories.json');
    final data = jsonDecode(raw) as List<dynamic>;
    return data
        .map((item) => MockCategory.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<MockPromotion>> getPromotions() async {
    final raw = await rootBundle.loadString('assets/mock/promotions.json');
    final data = jsonDecode(raw) as List<dynamic>;
    return data
        .map((item) => MockPromotion.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<MockOrder>> getOrders() async {
    final raw = await rootBundle.loadString('assets/mock/orders.json');
    final data = jsonDecode(raw) as List<dynamic>;
    return data
        .map((item) => MockOrder.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}

