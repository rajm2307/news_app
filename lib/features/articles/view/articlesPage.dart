import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:news_app/features/articleDetail/view/articleDetailPage.dart';
import 'package:news_app/features/articles/controller/articlesPageController.dart';
import 'package:news_app/features/bookmark/controller/bookmarkController.dart';
import 'package:news_app/features/homePage/view/homePage.dart';
import 'package:news_app/models/article/articleModel.dart';
import 'package:shimmer/shimmer.dart';
import 'package:timeago/timeago.dart' as timeago;

class CategoryArticlesPage extends ConsumerStatefulWidget {
  static const String name = 'CategoryArticlesPage';

  final String category;
  final String displayName;

  const CategoryArticlesPage({
    super.key,
    required this.category,
    required this.displayName,
  });

  @override
  ConsumerState<CategoryArticlesPage> createState() =>
      _CategoryArticlesPageState();
}

class _CategoryArticlesPageState extends ConsumerState<CategoryArticlesPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
 
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = ref.read(categoryArticlesProvider.notifier);
      notifier.initialize(widget.category, widget.displayName);
      notifier.fetchArticles(context);
    });
 
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      final state = ref.read(categoryArticlesProvider);
      if (!state.isLoadingMore && state.hasMore) {
        ref.read(categoryArticlesProvider.notifier).loadMoreArticles(context);
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(categoryArticlesProvider);
    final notifier = ref.read(categoryArticlesProvider.notifier);
 
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: colorScheme.surface,
 
      appBar: AppBar(
        title: Text(
          widget.displayName,
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: colorScheme.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colorScheme.primary,
                colorScheme.primary.withOpacity(0.8),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.pushReplacementNamed(HomePage.name);
        },
        backgroundColor: colorScheme.primary,
        child: const Icon(Icons.home, color: Colors.white),
      ),
 
      body:
          state.isLoading
              ? _buildShimmerEffect(isDark)
              : state.error != null || state.articles.isEmpty
              ? _buildErrorView(notifier, colorScheme)
              : RefreshIndicator(
                onRefresh: () => notifier.refreshArticles(context),
                color: colorScheme.primary,
                child: CustomScrollView(
                  controller: _scrollController,
                  slivers: [ 
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.all(20.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${state.totalResults} Articles',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onSurface.withOpacity(0.7),
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'Swipe down to refresh',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: colorScheme.onSurface.withOpacity(0.5),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
 
                    SliverPadding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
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
              ),
    );
  }
 
  Widget _buildShimmerEffect(bool isDark) {
    final baseColor = isDark ? Colors.grey[800]! : Colors.grey[300]!;
    final highlightColor = isDark ? Colors.grey[700]! : Colors.grey[100]!;

    return ListView.builder(
      padding: EdgeInsets.all(16.w),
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
 
  Widget _buildErrorView(
    CategoryArticlesController notifier,
    ColorScheme colorScheme,
  ) {
    final state = ref.watch(categoryArticlesProvider);
    final isEmpty = state.articles.isEmpty;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isEmpty ? Icons.article_outlined : Icons.error_outline,
              size: 64.sp,
              color:
                  isEmpty
                      ? Colors.orange.withOpacity(0.5)
                      : Colors.red.withOpacity(0.5),
            ),
            SizedBox(height: 16.h),
            Text(
              isEmpty ? 'No Articles Found' : 'Oops! Something went wrong',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              isEmpty
                  ? 'No articles available in ${widget.displayName}.\nPlease try again later.'
                  : state.error ?? 'Unable to load articles.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                color: colorScheme.onSurface.withOpacity(0.6),
                height: 1.5,
              ),
            ),
            SizedBox(height: 24.h),
            ElevatedButton.icon(
              onPressed: () => notifier.fetchArticles(context),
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
}
 
class ArticleCard extends ConsumerWidget {
  final ArticleModel article;

  const ArticleCard({super.key, required this.article});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(bookmarkProvider);
    final notifier = ref.read(bookmarkProvider.notifier);
 
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color:
                isDark
                    ? Colors.black.withOpacity(0.2)
                    : Colors.black.withOpacity(0.05),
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
                          errorBuilder:
                              (_, __, ___) =>
                                  _buildPlaceholderImage(colorScheme),
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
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
