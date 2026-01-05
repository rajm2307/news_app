import 'package:go_router/go_router.dart';
import 'package:news_app/features/articleDetail/view/articleDetailPage.dart';
import 'package:news_app/features/articleDetail/view/webView.dart';
import 'package:news_app/features/articles/view/articlesPage.dart';
import 'package:news_app/features/bookmark/view/bookmark.dart';
import 'package:news_app/features/homepage/view/homepage.dart';
import 'package:news_app/features/setting/view/setting.dart';
import 'package:news_app/features/splashScreen.dart';
import 'package:news_app/models/article/articleModel.dart';

final GoRouter _router = GoRouter(
  initialLocation: '/SplashPage',
  debugLogDiagnostics: true,

  routes: [
    GoRoute(
      path: '/SplashPage',
      name: SplashPage.name,
      builder: (context, state) {
        return const SplashPage();
      },
    ),
    GoRoute(
      path: '/HomePage',
      name: HomePage.name,
      builder: (context, state) {
        return const HomePage();
      },
    ),
    GoRoute(
      path: '/bookmarks',
      name: BookmarkPage.name,
      builder: (context, state) {
        return const BookmarkPage();
      },
    ),
    GoRoute(
      path: '/settings',
      name: SettingsPage.name,
      builder: (context, state) {
        return const SettingsPage();
      },
    ),
    GoRoute(
      name: CategoryArticlesPage.name,
      path: '/category-articles',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        return CategoryArticlesPage(
          category: extra['category'] as String,
          displayName: extra['displayName'] as String,
        );
      },
    ),

    // Article Detail Page Route
    GoRoute(
      name: ArticleDetailPage.name,
      path: '/article-detail',
      builder: (context, state) {
        final article = state.extra as ArticleModel;
        return ArticleDetailPage(article: article);
      },
    ),

    // Article WebView Page Route
    GoRoute(
      name: ArticleWebViewPage.name,
      path: '/article-webview',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        return ArticleWebViewPage(
          url: extra['url'] as String,
          title: extra['title'] as String,
        );
      },
    ),
  ],
);

final GoRouter getRouter = _router;
