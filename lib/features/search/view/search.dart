import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:news_app/features/articleDetail/view/articleDetailPage.dart';
import 'package:news_app/features/bookmark/controller/bookmarkController.dart';
import 'package:news_app/features/search/controller/searchController.dart';
import 'package:news_app/models/article/articleModel.dart';
import 'package:shimmer/shimmer.dart';
import 'package:timeago/timeago.dart' as timeago;

class SearchPage extends ConsumerStatefulWidget {
  static const String name = 'SearchPage';

  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
 
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(searchProvider.notifier).loadRecentSearches();
    });
 
    _scrollController.addListener(_onScroll);
 
    _searchFocusNode.requestFocus();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      final state = ref.read(searchProvider);
      if (!state.isLoadingMore && state.hasMore && state.query.isNotEmpty) {
        ref.read(searchProvider.notifier).loadMoreArticles(context);
      }
    }
  }

  void _onSearchChanged(String query) { 
    _debounceTimer?.cancel();
 
    ref.read(searchProvider.notifier).updateQuery(query);
 
    if (query.trim().isNotEmpty) {
      _debounceTimer = Timer(const Duration(milliseconds: 500), () {
        ref.read(searchProvider.notifier).searchArticles(context, query.trim());
      });
    } else { 
      ref.read(searchProvider.notifier).clearResults();
    }
  }

  void _onRecentSearchTapped(String query) {
    _searchController.text = query;
    _onSearchChanged(query);
  }

  void _clearSearch() {
    _searchController.clear();
    ref.read(searchProvider.notifier).clearResults();
    _searchFocusNode.requestFocus();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.r),
          topRight: Radius.circular(24.r),
        ),
      ),
      child: Column(
        children: [ 
          Container(
            margin: EdgeInsets.only(top: 12.h, bottom: 8.h),
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: colorScheme.onSurface.withOpacity(0.2),
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
 
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close, color: colorScheme.onSurface),
                ),
              ],
            ),
          ),
 
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? colorScheme.surface : colorScheme.surface,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color:
                      _searchFocusNode.hasFocus
                          ? colorScheme.primary
                          : colorScheme.onSurface.withOpacity(0.2),
                  width: 1.5,
                ),
              ),
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                onChanged: _onSearchChanged,
                onSubmitted:
                    (value) => ref
                        .read(searchProvider.notifier)
                        .saveRecentSearch(state.query),
                style: TextStyle(fontSize: 14.sp),
                decoration: InputDecoration(
                  hintText: 'Search for news, topics, sources...',
                  hintStyle: TextStyle(
                    color: colorScheme.onSurface.withOpacity(0.4),
                    fontSize: 14.sp,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: colorScheme.onSurface.withOpacity(0.6),
                    size: 20.sp,
                  ),
                  suffixIcon:
                      _searchController.text.isNotEmpty
                          ? IconButton(
                            icon: Icon(
                              Icons.clear,
                              color: colorScheme.onSurface.withOpacity(0.6),
                              size: 20.sp,
                            ),
                            onPressed: _clearSearch,
                          )
                          : null,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 14.h,
                  ),
                ),
              ),
            ),
          ),

          SizedBox(height: 16.h),
 
          Expanded(child: _buildContent(state, colorScheme, isDark)),
        ],
      ),
    );
  }

  Widget _buildContent(
    SearchState state,
    ColorScheme colorScheme,
    bool isDark,
  ) { 
    if (state.isLoading) {
      return _buildShimmerEffect(isDark);
    }
 
    if (state.query.isEmpty && state.articles.isEmpty) {
      return _buildRecentSearches(state, colorScheme);
    }
 
    if (state.error != null) {
      return _buildErrorView(state, colorScheme);
    }
 
    if (state.articles.isEmpty && state.query.isNotEmpty) {
      return _buildNoResults(state, colorScheme);
    }
 
    if (state.articles.isNotEmpty) {
      return _buildResults(state, colorScheme);
    }
 
    return _buildEmptyState(colorScheme);
  }
 
  Widget _buildRecentSearches(SearchState state, ColorScheme colorScheme) {
    if (state.recentSearches.isEmpty) {
      return _buildEmptyState(colorScheme);
    }

    return ListView(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Searches',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            TextButton(
              onPressed: () {
                ref.read(searchProvider.notifier).clearRecentSearches();
              },
              child: Text(
                'Clear All',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        ...state.recentSearches.map((query) {
          return Container(
            margin: EdgeInsets.only(bottom: 8.h),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: colorScheme.onSurface.withOpacity(0.1)),
            ),
            child: ListTile(
              leading: Icon(
                Icons.history,
                color: colorScheme.onSurface,
                size: 20.sp,
              ),
              title: Text(
                query,
                style: TextStyle(fontSize: 14.sp, color: colorScheme.onSurface),
              ),
              trailing: IconButton(
                icon: Icon(Icons.arrow_upward, size: 18.sp),
                color: colorScheme.onSurface.withOpacity(0.6),
                onPressed: () => _onRecentSearchTapped(query),
              ),
              onTap: () => _onRecentSearchTapped(query),
            ),
          );
        }),
      ],
    );
  }
 
  Widget _buildResults(SearchState state, ColorScheme colorScheme) {
    return RefreshIndicator(
      onRefresh: () async {
        if (state.query.isNotEmpty) {
          await ref
              .read(searchProvider.notifier)
              .searchArticles(context, state.query);
        }
      },
      color: colorScheme.primary,
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [ 
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              child: Text(
                '${state.totalResults} results found for "${state.query}"',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ),
          ),
 
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final article = state.articles[index];
                return ArticleCard(article: article);
              }, childCount: state.articles.length),
            ),
          ),
 
          if (state.isLoadingMore)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(16.h),
                child: Center(
                  child: CircularProgressIndicator(
                    color: colorScheme.primary,
                    strokeWidth: 2,
                  ),
                ),
              ),
            ),
 
          if (!state.hasMore && state.articles.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(16.h),
                child: Center(
                  child: Text(
                    'You\'ve reached the end',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: colorScheme.onSurface.withOpacity(0.6),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),

          SliverToBoxAdapter(child: SizedBox(height: 24.h)),
        ],
      ),
    );
  }
 
  Widget _buildEmptyState(ColorScheme colorScheme) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64.sp,
              color: colorScheme.onSurface.withOpacity(0.3),
            ),
            SizedBox(height: 16.h),
            Text(
              'Search for news',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Type in the search bar to find articles\nabout topics that interest you',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                color: colorScheme.onSurface.withOpacity(0.6),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
 
  Widget _buildNoResults(SearchState state, ColorScheme colorScheme) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64.sp,
              color: colorScheme.onSurface.withOpacity(0.3),
            ),
            SizedBox(height: 16.h),
            Text(
              'No results found',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'No articles found for "${state.query}".\nTry different keywords',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                color: colorScheme.onSurface.withOpacity(0.6),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
 
  Widget _buildErrorView(SearchState state, ColorScheme colorScheme) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64.sp,
              color: Colors.red.withOpacity(0.5),
            ),
            SizedBox(height: 16.h),
            Text(
              'Oops! Something went wrong',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              state.error ?? 'Unable to load results',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                color: colorScheme.onSurface.withOpacity(0.6),
                height: 1.5,
              ),
            ),
            SizedBox(height: 24.h),
            ElevatedButton.icon(
              onPressed: () {
                if (state.query.isNotEmpty) {
                  ref
                      .read(searchProvider.notifier)
                      .searchArticles(context, state.query);
                }
              },
              icon: Icon(Icons.refresh, size: 20.sp),
              label: Text('Try Again', style: TextStyle(fontSize: 16.sp)),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 12.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerEffect(bool isDark) {
    final baseColor = isDark ? Colors.grey[800]! : Colors.grey[300]!;
    final highlightColor = isDark ? Colors.grey[700]! : Colors.grey[100]!;

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Padding(
          padding: EdgeInsets.only(bottom: 16.h),
          child: Shimmer.fromColors(
            baseColor: baseColor,
            highlightColor: highlightColor,
            child: Container(
              height: 120.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
          ),
        );
      },
    );
  }
} 
class ArticleCard extends ConsumerWidget {
  final ArticleModel article;

  const ArticleCard({super.key, required this.article});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final state = ref.watch(bookmarkProvider);
    final notifier = ref.read(bookmarkProvider.notifier);
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: colorScheme.onSurface.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                context.pushNamed(ArticleDetailPage.name, extra: article);
              },
              borderRadius: BorderRadius.circular(12.r),
              child: Padding(
                padding: EdgeInsets.all(12.w),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [ 
                    if (article.urlToImage != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8.r),
                        child: Image.network(
                          article.urlToImage!,
                          width: 100.w,
                          height: 100.h,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return _buildPlaceholderImage(colorScheme);
                          },
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return _buildPlaceholderImage(colorScheme);
                          },
                        ),
                      )
                    else
                      _buildPlaceholderImage(colorScheme),

                    SizedBox(width: 12.w),
 
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [  
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  article.sourceName,
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    color: colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                '•',
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: colorScheme.onSurface.withOpacity(0.4),
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                timeago.format(article.publishedAt),
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: colorScheme.onSurface.withOpacity(0.5),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 6.h),
 
                          Text(
                            article.title,
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                              height: 1.3,
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
 
                          if (article.author != null) ...[
                            SizedBox(height: 6.h),
                            Text(
                              'By ${article.author}',
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: colorScheme.onSurface.withOpacity(0.6),
                                fontStyle: FontStyle.italic,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ), 
          Positioned(
            top: 0.h,
            right: 0.w,
            bottom: 100.h,
            child: IconButton(
              icon: Icon(
                state.any((item) => item.url == article.url)
                    ? Icons.bookmark
                    : Icons.bookmark_border,
                color: colorScheme.primary,
                size: 22.sp,
              ),
              onPressed: () async {
                await notifier.toggleBookmark(article);
                final isBookmarked = notifier.isBookmarked(article);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isBookmarked
                          ? 'Article bookmarked'
                          : 'Article removed from bookmarks',
                    ),
                    duration: const Duration(seconds: 2),
                    backgroundColor: colorScheme.inverseSurface,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderImage(ColorScheme colorScheme) {
    return Container(
      width: 100.w,
      height: 100.h,
      decoration: BoxDecoration(
        color: colorScheme.onSurface.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Icon(
        Icons.image_outlined,
        size: 40.sp,
        color: colorScheme.onSurface.withOpacity(0.3),
      ),
    );
  }
}
