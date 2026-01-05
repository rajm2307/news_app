import 'package:flutter/material.dart'; 
import 'package:flutter_riverpod/legacy.dart';
import 'package:news_app/features/articles/helper/articlesPageHelper.dart'; 
import 'package:news_app/models/article/articleModel.dart'; 

class CategoryArticlesState {
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;
  final List<ArticleModel> articles;
  final int currentPage;
  final int totalResults;
  final bool hasMore;
  final String category;
  final String categoryDisplayName;

  CategoryArticlesState({
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
    this.articles = const [],
    this.currentPage = 1,
    this.totalResults = 0,
    this.hasMore = true,
    this.category = '',
    this.categoryDisplayName = '',
  });

  CategoryArticlesState copyWith({
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    List<ArticleModel>? articles,
    int? currentPage,
    int? totalResults,
    bool? hasMore,
    String? category,
    String? categoryDisplayName,
  }) {
    return CategoryArticlesState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: error,
      articles: articles ?? this.articles,
      currentPage: currentPage ?? this.currentPage,
      totalResults: totalResults ?? this.totalResults,
      hasMore: hasMore ?? this.hasMore,
      category: category ?? this.category,
      categoryDisplayName: categoryDisplayName ?? this.categoryDisplayName,
    );
  }
}

class CategoryArticlesController extends StateNotifier<CategoryArticlesState> {
  final CategoryArticlesHelper _helper = CategoryArticlesHelper();
  static const int _pageSize = 10;
  static const String _country = 'us';

  CategoryArticlesController() : super(CategoryArticlesState());
 
  void initialize(String category, String displayName) {
    state = state.copyWith(
      category: category,
      categoryDisplayName: displayName,
    );
  }
 
  Future<void> fetchArticles(BuildContext context) async {
    if (state.category.isEmpty) {
      state = state.copyWith(error: 'Category not set');
      return;
    }

    state = state.copyWith(
      isLoading: true,
      error: null,
      currentPage: 1,
      articles: [],
    );

    final result = await _helper.fetchCategoryArticles(
      context,
      state.category,
      page: 1,
      pageSize: _pageSize,
      country: _country,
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
                onPressed: () => fetchArticles(context),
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

        if (context.mounted && response.articles.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No articles found in this category'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 2),
            ),
          );
        }
      },
    );
  }
 
  Future<void> loadMoreArticles(BuildContext context) async { 
    if (state.isLoadingMore || !state.hasMore || state.isLoading) return;

    state = state.copyWith(isLoadingMore: true);

    final nextPage = state.currentPage + 1;

    final result = await _helper.fetchCategoryArticles(
      context,
      state.category,
      page: nextPage,
      pageSize: _pageSize,
      country: _country,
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
 
  Future<void> refreshArticles(BuildContext context) async {
    await fetchArticles(context);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Articles refreshed'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 1),
        ),
      );
    }
  }
 
  void reset() {
    state = CategoryArticlesState();
  }
}
 
final categoryArticlesProvider = StateNotifierProvider.autoDispose<
  CategoryArticlesController,
  CategoryArticlesState
>((ref) => CategoryArticlesController());

// final categoryArticlesProvider =
//     StateNotifierProvider<CategoryArticlesController, CategoryArticlesState>(
//   (ref) => CategoryArticlesController(),
// );
