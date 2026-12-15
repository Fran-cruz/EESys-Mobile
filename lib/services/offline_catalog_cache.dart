import 'dart:convert';

import 'package:hive/hive.dart';

import '../screens/home_page/data_model/get_categories_drawer_data_model.dart';
import '../screens/home_page/data_model/new_product_data.dart';

/// Persistent catalog cache used when the API is unavailable.
class OfflineCatalogCache {
  static const _productsBoxName = 'offlineCatalogProducts';
  static const _categoriesBoxName = 'offlineCatalogCategories';

  static String key({
    List<Map<String, dynamic>>? filters,
    int? page,
    int? limit,
  }) {
    return jsonEncode({
      'filters': filters ?? const <Map<String, dynamic>>[],
      'page': page ?? 1,
      'limit': limit ?? 15,
    });
  }

  static Future<NewProductsModel?> readProducts(String cacheKey) async {
    final box = await Hive.openBox<NewProductsModel>(_productsBoxName);
    return box.get(cacheKey);
  }

  static Future<void> writeProducts(
      String cacheKey, NewProductsModel model) async {
    final box = await Hive.openBox<NewProductsModel>(_productsBoxName);
    await box.put(cacheKey, model);
  }

  static Future<GetDrawerCategoriesData?> readCategories(
      String cacheKey) async {
    final box = await Hive.openBox<GetDrawerCategoriesData>(_categoriesBoxName);
    return box.get(cacheKey);
  }

  static Future<void> writeCategories(
      String cacheKey, GetDrawerCategoriesData model) async {
    final box = await Hive.openBox<GetDrawerCategoriesData>(_categoriesBoxName);
    await box.put(cacheKey, model);
  }
}
