class Formatters {
  Formatters._();

  static String price(double price) {
    if (price >= 1000) {
      return '\$${price.toStringAsFixed(0).replaceAllMapped(
            RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
            (m) => '${m[1]},',
          )}';
    }
    return '\$${price.toStringAsFixed(2)}';
  }

  static String reviewCount(int count) {
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}k reviews';
    }
    return '$count reviews';
  }

  static String category(String raw) {
    return raw.split(' ').map((w) {
      if (w.isEmpty) return w;
      return w[0].toUpperCase() + w.substring(1);
    }).join(' ');
  }

  static String shortTitle(String title, {int wordCount = 4}) {
    final words = title.split(' ');
    if (words.length <= wordCount) return title;
    return '${words.take(wordCount).join(' ')}...';
  }
}
