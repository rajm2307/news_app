import 'dart:convert'; 
import 'package:shared_preferences/shared_preferences.dart';
import 'package:news_app/models/article/articleModel.dart';

class BookmarkHelper {
  static const String _key = 'bookmarked_articles';

   Future<void> saveBookmarks(List<ArticleModel> articles) async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedData = jsonEncode(
      articles.map((article) => article.toJson()).toList(),
    );
    await prefs.setString(_key, encodedData);
  }

   Future<List<ArticleModel>> loadBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? savedData = prefs.getString(_key);
    if (savedData != null) {
      final List decodedData = jsonDecode(savedData);
      return decodedData.map((item) => ArticleModel.fromJson(item)).toList();
    }
    return [];
  }
}