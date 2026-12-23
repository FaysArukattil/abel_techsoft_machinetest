import 'package:flutter/foundation.dart';
import '../models/product_model.dart';
import '../services/cache_service.dart';
import '../services/product_service.dart';

enum ViewState { loading, success, empty, error }

class ProductController extends ChangeNotifier {
  ProductController(this._service, this._cache);
  final ProductService _service;
  final CacheService _cache;

  ViewState state = ViewState.loading;
  List<ProductModel> products = [];
  bool isOffline = false;
  bool loadMoreFailed = false;
  bool _busy = false;
  int _total = 0;

  String searchQuery = '';
  String? selectedCategory;

  bool get hasMore =>
      !isOffline &&
      searchQuery.isEmpty &&
      selectedCategory == null &&
      products.length < _total;

  List<String> get categories {
    final set = <String>{};
    for (final p in products) {
      if (p.category.isNotEmpty) set.add(p.category);
    }
    final list = set.toList()..sort();
    return list;
  }

  List<ProductModel> get filteredProducts {
    final q = searchQuery.trim().toLowerCase();
    return products.where((p) {
      if (selectedCategory != null && p.category != selectedCategory) {
        return false;
      }
      if (q.isEmpty) return true;
      return p.title.toLowerCase().contains(q) ||
          p.brand.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q);
    }).toList();
  }

  void setSearchQuery(String value) {
    if (searchQuery == value) return;
    searchQuery = value;
    notifyListeners();
  }

  void setCategory(String? category) {
    if (selectedCategory == category) return;
    selectedCategory = category;
    notifyListeners();
  }

  void clearFilters() {
    if (searchQuery.isEmpty && selectedCategory == null) return;
    searchQuery = '';
    selectedCategory = null;
    notifyListeners();
  }

  /// First load, retry and pull to refresh.
  Future<void> load() async {
    if (_busy) return;
    _busy = true;
    loadMoreFailed = false;
    if (products.isEmpty) state = ViewState.loading;
    notifyListeners();
    try {
      final page = await _service.fetchProducts();
      products = page.products;
      _total = page.total;
      isOffline = false;
      state = products.isEmpty ? ViewState.empty : ViewState.success;
      await _saveCache();
    } catch (_) {
      final cached = await _readCache();
      if (cached.isNotEmpty) products = cached;
      isOffline = products.isNotEmpty;
      state = isOffline ? ViewState.success : ViewState.error;
    }
    _busy = false;
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (_busy || !hasMore) return;
    _busy = true;
    loadMoreFailed = false;
    notifyListeners();
    try {
      final page = await _service.fetchProducts(skip: products.length);
      products = [...products, ...page.products];
      _total = page.products.isEmpty ? products.length : page.total;
      await _saveCache();
    } catch (_) {
      loadMoreFailed = true;
    }
    _busy = false;
    notifyListeners();
  }

  // A cache problem must never break a working online session.
  Future<void> _saveCache() async {
    try {
      await _cache.save(products);
    } catch (_) {}
  }

  Future<List<ProductModel>> _readCache() async {
    try {
      return await _cache.load();
    } catch (_) {
      return [];
    }
  }
}
