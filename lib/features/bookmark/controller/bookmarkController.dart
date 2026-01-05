import 'package:flutter_riverpod/legacy.dart';
import 'package:news_app/features/bookmark/helper/bookmarkHelper.dart';
import 'package:news_app/models/article/articleModel.dart';

final bookmarkProvider =
    StateNotifierProvider<BookmarkNotifier, List<ArticleModel>>((ref) {
      return BookmarkNotifier();
    });

class BookmarkState {
  final List<ArticleModel> bookmarks;
  final bool isBookmarked;

  BookmarkState({this.bookmarks = const [], this.isBookmarked = false});

  BookmarkState copyWith({List<ArticleModel>? bookmarks, bool? isBookmarked}) {
    return BookmarkState(
      bookmarks: bookmarks ?? this.bookmarks,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }
}

class BookmarkNotifier extends StateNotifier<List<ArticleModel>> {
  final BookmarkHelper _helper = BookmarkHelper();

  BookmarkNotifier() : super([]) {
    _init();  
  }

  Future<void> _init() async {
    state = await _helper.loadBookmarks();
  }

  Future<void> toggleBookmark(ArticleModel article) async {
    final isExisting = state.any((item) => item.url == article.url);
    

    if (isExisting) {
      state = state.where((item) => item.url != article.url).toList();

    } else {
      state = [...state, article];
    }

    
    await _helper.saveBookmarks(state);
  }

  bool isBookmarked(ArticleModel article) {
    return state.any((item) => item.url == article.url);
  }
}
