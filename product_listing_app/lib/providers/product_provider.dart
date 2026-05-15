import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/product_service.dart';
import '../constants/app_constants.dart';

enum LoadState { initial, loading, loaded, error }

class ProductProvider extends ChangeNotifier {
  final ProductService _service = ProductService();

  // ── State ──────────────────────────────────────────────
  LoadState _state = LoadState.initial;
  List<Product> _all = [];
  List<Product> _filtered = [];
  String _error = '';

  // ── UI Preferences ─────────────────────────────────────
  String _query = '';
  String _category = 'All';
  SortOption _sort = SortOption.featured;
  ViewMode _viewMode = ViewMode.grid;
  final Set<int> _favourites = {};

  // Debounce timer for search
  Timer? _debounce;

  // ── Getters ────────────────────────────────────────────
  LoadState get state => _state;
  List<Product> get products => _filtered;
  String get error => _error;
  String get query => _query;
  String get category => _category;
  SortOption get sort => _sort;
  ViewMode get viewMode => _viewMode;
  Set<int> get favourites => _favourites;
  bool isFavourite(int id) => _favourites.contains(id);

  int get totalCount => _all.length;
  int get filteredCount => _filtered.length;

  List<String> get categories {
    final cats = _all.map((p) => p.category).toSet().toList()..sort();
    return ['All', ...cats];
  }

  /// Returns category → product count map.
  Map<String, int> get categoryCounts {
    final counts = <String, int>{'All': _all.length};
    for (final p in _all) {
      counts[p.category] = (counts[p.category] ?? 0) + 1;
    }
    return counts;
  }

  bool get hasActiveFilters =>
      _category != 'All' || _query.isNotEmpty || _sort != SortOption.featured;

  // ── Actions ────────────────────────────────────────────
  Future<void> loadProducts() async {
    _state = LoadState.loading;
    _error = '';
    notifyListeners();

    try {
      _all = await _service.fetchProducts();
      _applyFilters();
      _state = LoadState.loaded;
    } catch (e) {
      _error = e.toString();
      _state = LoadState.error;
    }
    notifyListeners();
  }

  void setQuery(String q) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: AppConstants.searchDebounceMs),
      () {
        _query = q.trim();
        _applyFilters();
        notifyListeners();
      },
    );
  }

  void setCategory(String cat) {
    if (_category == cat) return;
    _category = cat;
    _applyFilters();
    notifyListeners();
  }

  void setSort(SortOption option) {
    if (_sort == option) return;
    _sort = option;
    _applyFilters();
    notifyListeners();
  }

  void setViewMode(ViewMode mode) {
    if (_viewMode == mode) return;
    _viewMode = mode;
    notifyListeners();
  }

  void toggleFavourite(int id) {
    if (_favourites.contains(id)) {
      _favourites.remove(id);
    } else {
      _favourites.add(id);
    }
    notifyListeners();
  }

  void clearFilters() {
    _query = '';
    _category = 'All';
    _sort = SortOption.featured;
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    var result = _all.where((p) {
      final matchCat = _category == 'All' || p.category == _category;
      final matchQ = _query.isEmpty ||
          p.title.toLowerCase().contains(_query.toLowerCase()) ||
          p.category.toLowerCase().contains(_query.toLowerCase());
      return matchCat && matchQ;
    }).toList();

    switch (_sort) {
      case SortOption.featured:
        break; // original order
      case SortOption.priceLow:
        result.sort((a, b) => a.price.compareTo(b.price));
      case SortOption.priceHigh:
        result.sort((a, b) => b.price.compareTo(a.price));
      case SortOption.ratingHigh:
        result.sort((a, b) => b.rating.rate.compareTo(a.rating.rate));
      case SortOption.nameAZ:
        result.sort((a, b) => a.title.compareTo(b.title));
      case SortOption.nameZA:
        result.sort((a, b) => b.title.compareTo(a.title));
    }

    _filtered = result;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _service.dispose();
    super.dispose();
  }
}
