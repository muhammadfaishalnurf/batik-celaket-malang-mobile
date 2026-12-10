import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:batik_celaket/features/catalog/repositories/product_repository.dart';
import 'package:batik_celaket/features/catalog/models/catalog_models.dart';

class CatalogViewModel extends ChangeNotifier {
  CatalogViewModel(this._repository);

  final ProductRepository _repository;
  List<Product> products = const [];
  List<Category> categories = const [];
  String? error;
  String? categoriesError;
  bool loading = false;
  bool categoriesLoading = false;
  String? tag;
  String? category;
  bool _categoriesLoaded = false;
  int _loadGeneration = 0;

  Future<void> load() async {
    final generation = ++_loadGeneration;
    loading = true;
    error = null;
    notifyListeners();
    final productRequest = _repository.getProducts(tag: tag, category: category);
    final categoryRequest = _categoriesLoaded
        ? Future<List<Category>>.value(categories)
        : _repository.getCategories();
    try {
      final page = await productRequest;
      if (generation == _loadGeneration) products = page.items;
    } catch (exception) {
      if (generation == _loadGeneration) {
        error = exception.toString().replaceFirst('Exception: ', '');
      }
    }
    try {
      final loadedCategories = await categoryRequest;
      if (generation == _loadGeneration) {
        categories = loadedCategories;
        categoriesError = null;
        _categoriesLoaded = true;
      }
    } catch (exception) {
      if (generation == _loadGeneration) {
        categoriesError = exception.toString().replaceFirst('Exception: ', '');
      }
    }
    if (generation == _loadGeneration) {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> loadCategories() async {
    try {
      categories = await _repository.getCategories();
      categoriesError = null;
      _categoriesLoaded = true;
    } catch (exception) {
      categoriesError = exception.toString().replaceFirst('Exception: ', '');
    }
    notifyListeners();
  }

  Future<void> setTag(String? value) async {
    tag = value;
    category = null;
    await load();
  }

  Future<void> setCategory(String? value) async {
    category = value;
    tag = null;
    await load();
  }

  Future<Product> loadProduct(String id) => _repository.getProduct(id);
}
