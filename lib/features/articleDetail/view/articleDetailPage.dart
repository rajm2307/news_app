import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:news_app/features/articleDetail/view/webView.dart';
import 'package:news_app/features/bookmark/controller/bookmarkController.dart';
import 'package:news_app/features/homepage/view/homepage.dart';
import 'package:news_app/models/article/articleModel.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:url_launcher/url_launcher.dart';
import 'package:go_router/go_router.dart';

class ArticleDetailPage extends ConsumerStatefulWidget {
  static const String name = 'ArticleDetailPage';
  final ArticleModel article;

  const ArticleDetailPage({super.key, required this.article});

  @override
  ConsumerState<ArticleDetailPage> createState() => _ArticleDetailPageState();
}

class _ArticleDetailPageState extends ConsumerState<ArticleDetailPage> {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(bookmarkProvider);
    final notifier = ref.read(bookmarkProvider.notifier);
 
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: colorScheme.surface,
 
      appBar: AppBar(
        title: Text(
          widget.article.sourceName,
          style: TextStyle(
            fontSize: 18.sp,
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
        actions: [ 
          // IconButton(
          //   icon: Icon(Icons.share, color: Colors.white, size: 22.sp),
          //   onPressed: () => _shareArticle(context),
          // ), 
          IconButton(
            icon: Icon(
              state.any((item) => item.url == widget.article.url)
                  ? Icons.bookmark
                  : Icons.bookmark_border,
              color: Colors.white,
              size: 22.sp,
            ),
            onPressed: () async {
              await notifier.toggleBookmark(widget.article);
              final isBookmarked = notifier.isBookmarked(widget.article);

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
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.pushReplacementNamed(HomePage.name);
        },
        backgroundColor: colorScheme.primary,
        child: const Icon(Icons.home, color: Colors.white),
      ), 
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [ 
            if (widget.article.urlToImage != null)
              Hero(
                tag: 'article-${widget.article.url}',
                child: Image.network(
                  widget.article.urlToImage!,
                  width: double.infinity,
                  height: 250.h,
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
 
            Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [ 
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Text(
                      widget.article.sourceName,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),
 
                  Text(
                    widget.article.title,
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                      height: 1.3,
                    ),
                  ),
                  SizedBox(height: 16.h),
 
                  Row(
                    children: [ 
                      if (widget.article.author != null) ...[
                        Icon(
                          Icons.person_outline,
                          size: 16.sp,
                          color: colorScheme.onSurface.withOpacity(0.6),
                        ),
                        SizedBox(width: 4.w),
                        Flexible(
                          child: Text(
                            widget.article.author!,
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: colorScheme.onSurface.withOpacity(0.7),
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(width: 12.w),
                      ],
 
                      Icon(
                        Icons.access_time,
                        size: 16.sp,
                        color: colorScheme.onSurface.withOpacity(0.6),
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        timeago.format(widget.article.publishedAt),
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24.h),
 
                  Divider(
                    color: colorScheme.onSurface.withOpacity(0.2),
                    thickness: 1,
                  ),
                  SizedBox(height: 24.h),
 
                  if (widget.article.description != null) ...[
                    Text(
                      'Summary',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      widget.article.description!,
                      style: TextStyle(
                        fontSize: 15.sp,
                        color: colorScheme.onSurface.withOpacity(0.8),
                        height: 1.6,
                      ),
                    ),
                    SizedBox(height: 24.h),
                  ],
 
                  if (widget.article.content != null) ...[
                    Text(
                      'Preview',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      widget.article.content!,
                      style: TextStyle(
                        fontSize: 15.sp,
                        color: colorScheme.onSurface.withOpacity(0.8),
                        height: 1.6,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      '... (content truncated)',
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: colorScheme.onSurface.withOpacity(0.6),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    SizedBox(height: 24.h),
                  ],
 
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: colorScheme.primary.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: colorScheme.primary,
                          size: 20.sp,
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Text(
                            'Read the full article to get complete details',
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: colorScheme.primary,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 32.h),
 
                  SizedBox(
                    width: double.infinity,
                    height: 50.h,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        context.pushNamed(
                          ArticleWebViewPage.name,
                          extra: {
                            'url': widget.article.url,
                            'title': widget.article.title,
                          },
                        );
                      },
                      icon: Icon(Icons.article, size: 20.sp),
                      label: Text(
                        'Read Full Article',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorScheme.primary,
                        foregroundColor: Colors.white,
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),
 
                  SizedBox(
                    width: double.infinity,
                    height: 50.h,
                    child: OutlinedButton.icon(
                      onPressed:
                          () => _openInBrowser(context, widget.article.url),
                      icon: Icon(Icons.open_in_browser, size: 20.sp),
                      label: Text(
                        'Open in Browser',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colorScheme.primary,
                        side: BorderSide(color: colorScheme.primary, width: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 24.h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderImage(ColorScheme colorScheme) {
    return Container(
      width: double.infinity,
      height: 250.h,
      color: colorScheme.onSurface.withOpacity(0.1),
      child: Center(
        child: Icon(
          Icons.image_outlined,
          size: 80.sp,
          color: colorScheme.onSurface.withOpacity(0.3),
        ),
      ),
    );
  }

  Future<void> _openInBrowser(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    final colorScheme = Theme.of(context).colorScheme;
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Could not open article in browser'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
