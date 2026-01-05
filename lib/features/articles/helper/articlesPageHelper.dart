import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart';
import 'package:news_app/core/constants/api_response_type.dart';
import 'package:news_app/core/services/api_svc.dart';
import 'package:news_app/core/utiils/api_routes.dart';
import 'package:news_app/models/article/articleModel.dart';

class CategoryArticlesHelper {
  Future<Either<Failure, Success<ArticleListResponse>>> fetchCategoryArticles(
    BuildContext context,
    String category, {
    int page = 1,
    int pageSize = 10,
    String country = 'us',
  }) async {
    try {
      final url =
          '${ApiRoutes.topHeadlines}?category=$category&country=$country&page=$page&pageSize=$pageSize&apiKey=${ApiRoutes.apiKey}';

      final response = await ApiService.instance.get(url, context);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['status'] != 'ok') {
          return Left(
            Failure(errorMsg: data['message'] ?? 'Failed to fetch articles'),
          );
        }

        final articleResponse = ArticleListResponse.fromJson(data);

        return Right(Success(data: articleResponse));
      } else if (response.statusCode == 426) {
        return Left(
          Failure(
            errorMsg: 'API upgrade required. Please upgrade to developer plan.',
          ),
        );
      } else if (response.statusCode == 401) {
        return Left(Failure(errorMsg: 'Invalid API key'));
      } else if (response.statusCode == 429) {
        return Left(
          Failure(errorMsg: 'Too many requests. Please try again later.'),
        );
      } else {
        final data = jsonDecode(response.body);
        return Left(
          Failure(errorMsg: data['message'] ?? 'Failed to load articles'),
        );
      }
    } on SocketException {
      return Left(
        Failure(
          errorMsg:
              'No internet connection. Please check your network and try again.',
        ),
      );
    } catch (e) {
      return Left(
        Failure(errorMsg: 'Failed to load articles: ${e.toString()}'),
      );
    }
  }
}
