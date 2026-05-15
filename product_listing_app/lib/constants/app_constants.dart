class AppConstants {
  AppConstants._();

  static const String baseUrl = 'https://fakestoreapi.com';
  static const String productsEndpoint = '/products';
  static const int requestTimeoutSeconds = 15;
  static const int maxRetries = 3;
  static const String appName = 'ShopVerse';
  static const String appTagline = 'Discover · Browse · Buy';
  static const int splashDurationMs = 3000;
  static const int searchDebounceMs = 350;
}

enum SortOption {
  featured('Featured', 'Default order'),
  priceLow('Price: Low → High', 'Cheapest first'),
  priceHigh('Price: High → Low', 'Most expensive first'),
  ratingHigh('Top Rated', 'Highest rated first'),
  nameAZ('Name: A → Z', 'Alphabetical'),
  nameZA('Name: Z → A', 'Reverse alphabetical');

  const SortOption(this.label, this.description);
  final String label;
  final String description;
}

enum ViewMode { grid, list }
