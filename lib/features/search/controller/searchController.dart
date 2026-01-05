import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:news_app/features/search/helper/searchHelper.dart';
import 'package:news_app/models/article/articleModel.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SearchState {
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;
  final List<ArticleModel> articles;
  final int currentPage;
  final int totalResults;
  final bool hasMore;
  final String query;
  final List<String> recentSearches;

  SearchState({
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
    this.articles = const [],
    this.currentPage = 1,
    this.totalResults = 0,
    this.hasMore = true,
    this.query = '',
    this.recentSearches = const [],
  });

  SearchState copyWith({
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    List<ArticleModel>? articles,
    int? currentPage,
    int? totalResults,
    bool? hasMore,
    String? query,
    List<String>? recentSearches,
  }) {
    return SearchState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: error,
      articles: articles ?? this.articles,
      currentPage: currentPage ?? this.currentPage,
      totalResults: totalResults ?? this.totalResults,
      hasMore: hasMore ?? this.hasMore,
      query: query ?? this.query,
      recentSearches: recentSearches ?? this.recentSearches,
    );
  }
}

class SearchController extends StateNotifier<SearchState> {
  final SearchHelper _helper = SearchHelper();
  static const int _pageSize = 10;
  static const String _recentSearchesKey = 'recent_searches';
  static const int _maxRecentSearches = 5;

  SearchController() : super(SearchState());
 
  void updateQuery(String query) {
    state = state.copyWith(query: query);
  }
 
  Future<void> searchArticles(BuildContext context, String query) async {
    if (query.trim().isEmpty) {
      clearResults();
      return;
    }

    state = state.copyWith(
      isLoading: true,
      error: null,
      currentPage: 1,
      articles: [],
      query: query,
    );

    final result = await _helper.searchArticles(
      context,
      query,
      page: 1,
      pageSize: _pageSize,
    );

    result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.errorMsg);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(failure.errorMsg),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
              action: SnackBarAction(
                label: 'Retry',
                textColor: Colors.white,
                onPressed: () => searchArticles(context, query),
              ),
            ),
          );
        }
      },
      (success) {
        final response = success.data;
        final hasMore = response.articles.length < response.totalResults;

        state = state.copyWith(
          isLoading: false,
          articles: response.articles,
          totalResults: response.totalResults,
          currentPage: 1,
          hasMore: hasMore,
        );
 
      },
    );
  }
 
  Future<void> loadMoreArticles(BuildContext context) async { 
    if (state.isLoadingMore || !state.hasMore || state.isLoading) return;

    if (state.query.trim().isEmpty) return;

    state = state.copyWith(isLoadingMore: true);

    final nextPage = state.currentPage + 1;

    final result = await _helper.searchArticles(
      context,
      state.query,
      page: nextPage,
      pageSize: _pageSize,
    );

    result.fold(
      (failure) {
        state = state.copyWith(isLoadingMore: false);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to load more: ${failure.errorMsg}'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      },
      (success) {
        final response = success.data;
        final updatedArticles = [...state.articles, ...response.articles];
        final hasMore = updatedArticles.length < response.totalResults;

        state = state.copyWith(
          isLoadingMore: false,
          articles: updatedArticles,
          currentPage: nextPage,
          hasMore: hasMore,
        );
      },
    );
  }
 
  void clearResults() {
    state = state.copyWith(
      articles: [],
      error: null,
      query: '',
      currentPage: 1,
      totalResults: 0,
      hasMore: true,
    );
  }
 
  Future<void> loadRecentSearches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final searches = prefs.getStringList(_recentSearchesKey) ?? [];

      state = state.copyWith(recentSearches: searches);
    } catch (e) { 
    }
  }
 
  Future<void> saveRecentSearch(String query) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      List<String> searches = prefs.getStringList(_recentSearchesKey) ?? [];
 
      searches.remove(query);
 
      searches.insert(0, query);
 
      if (searches.length > _maxRecentSearches) {
        searches = searches.sublist(0, _maxRecentSearches);
      }
 
      await prefs.setStringList(_recentSearchesKey, searches);
 
      state = state.copyWith(recentSearches: searches);
    } catch (e) { 
    }
  }
 
  Future<void> clearRecentSearches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_recentSearchesKey);

      state = state.copyWith(recentSearches: []);
    } catch (e) { 
    }
  }
 
  void reset() {
    state = SearchState();
  }
}
 
final searchProvider =
    StateNotifierProvider.autoDispose<SearchController, SearchState>(
      (ref) => SearchController(),
    );
