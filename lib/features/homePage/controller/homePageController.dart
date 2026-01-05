import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:news_app/features/homePage/helper/homePageHelper.dart';
import 'package:news_app/models/category/categoryModel.dart';

class HomeState {
  final bool isLoading;
  final bool isApiConnected;
  final String? error;
  final int selectedCategoryIndex;
  final List<CategoryModel> categories;

  HomeState({
    this.isLoading = false,
    this.isApiConnected = false,
    this.error,
    this.selectedCategoryIndex = -1,
    this.categories = const [],
  });

  HomeState copyWith({
    bool? isLoading,
    bool? isApiConnected,
    String? error,
    int? selectedCategoryIndex,
    List<CategoryModel>? categories,
  }) {
    return HomeState(
      isLoading: isLoading ?? this.isLoading,
      isApiConnected: isApiConnected ?? this.isApiConnected,
      error: error,
      selectedCategoryIndex:
          selectedCategoryIndex ?? this.selectedCategoryIndex,
      categories: categories ?? this.categories,
    );
  }
}

class HomeController extends StateNotifier<HomeState> {
  final HomeHelper _helper = HomeHelper();

  HomeController() : super(HomeState());
 
  Future<void> fetchCategories(BuildContext context) async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await _helper.fetchCategoriesWithCounts(context);

    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          error: failure.errorMsg,
          categories: CategoryModel.getCategories(),
        );
 
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(failure.errorMsg),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
              action: SnackBarAction(
                label: 'Retry',
                textColor: Colors.white,
                onPressed: () => fetchCategories(context),
              ),
            ),
          );
        }
      },
      (success) {
        state = state.copyWith(
          isLoading: false,
          categories: success.data,
          isApiConnected: true,
        );
      },
    );
  }

  bool hasNoArticles() { 
    if (state.categories.isEmpty) return true;

    return state.categories.every((category) => category.articleCount == 0);
  }
 
  void clearSelection() {
    state = state.copyWith(selectedCategoryIndex: -1);
  }
 
  void reset() {
    state = HomeState(categories: CategoryModel.getCategories());
  }
 
  Future<void> refreshCategories(BuildContext context) async {
    await fetchCategories(context);
  }
}
 
final homeProvider =
    StateNotifierProvider.autoDispose<HomeController, HomeState>(
      (ref) => HomeController(),
    );
