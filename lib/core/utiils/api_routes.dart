class ApiRoutes {
  static String _newsApiKey = 'ea44d1e72d8c44b9b79c72f47786a9d4';
  static const String baseUrl = 'https://newsapi.org/v2';
  static const String topHeadlines = '$baseUrl/top-headlines';
  static const String everything = '$baseUrl/everything';

  // Categories
  static const List<String> categories = [
    'general',
    'business',
    'technology',
    'sports',
    'entertainment',
    'health',
    'science',
  ];

  static String get apiKey => _newsApiKey;
  static void updateApiKey(String newKey) {
    _newsApiKey = newKey;
  }
}
