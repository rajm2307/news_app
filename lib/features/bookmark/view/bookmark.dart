import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:news_app/features/articleDetail/view/articleDetailPage.dart';
import 'package:news_app/features/bookmark/controller/bookmarkController.dart';
import 'package:news_app/models/article/articleModel.dart';
import 'package:timeago/timeago.dart' as timeago;

class BookmarkPage extends ConsumerWidget {
  static const String name = 'BookmarkPage';

  const BookmarkPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarks = ref.watch(bookmarkProvider);
 
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'My Bookmarks',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: colorScheme.primary,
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
      body:
          bookmarks.isEmpty
              ? _buildEmptyState(colorScheme)
              : ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                itemCount: bookmarks.length,
                itemBuilder: (context, index) {
                  final article = bookmarks[index];
                  return Stack(
                    children: [ 
                      ArticleCard(article: article),
 
                      Positioned(
                        top: 0.h,
                        right: 0.w,
                        child: IconButton(
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.redAccent,
                          ),
                          onPressed:
                              () => ref
                                  .read(bookmarkProvider.notifier)
                                  .toggleBookmark(article),
                        ),
                      ),
                    ],
                  );
                },
              ),
    );
  }

  Widget _buildEmptyState(ColorScheme colorScheme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bookmark_border,
            size: 80.sp,
            color: colorScheme.onSurface.withOpacity(0.3),
          ),
          SizedBox(height: 16.h),
          Text(
            'No saved articles',
            style: TextStyle(
              fontSize: 16.sp,
              color: colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
        ],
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
