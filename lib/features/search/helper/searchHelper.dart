import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart';
import 'package:news_app/core/constants/api_response_type.dart';
import 'package:news_app/core/services/api_svc.dart';
import 'package:news_app/core/utiils/api_routes.dart';
import 'package:news_app/models/article/articleModel.dart';

class SearchHelper {
  Future<Either<Failure, Success<ArticleListResponse>>> searchArticles(
    BuildContext context,
    String query, {
    int page = 1,
    int pageSize = 10,
  }) async {
    try {
      if (query.trim().isEmpty) {
        return Left(Failure(errorMsg: 'Search query cannot be empty'));
      }

      final url =
          '${ApiRoutes.everything}?q=${Uri.encodeComponent(query)}&page=$page&pageSize=$pageSize&language=en&sortBy=publishedAt&apiKey=${ApiRoutes.apiKey}';
 

      final response = await ApiService.instance.get(url, context);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['status'] != 'ok') {
          return Left(
            Failure(errorMsg: data['message'] ?? 'Failed to search articles'),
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
      } else if (response.statusCode == 400) {
        final data = jsonDecode(response.body);
        return Left(
          Failure(errorMsg: data['message'] ?? 'Invalid search query'),
        );
      } else {
        final data = jsonDecode(response.body);
        return Left(
          Failure(errorMsg: data['message'] ?? 'Failed to search articles'),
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
        Failure(errorMsg: 'Failed to search articles: ${e.toString()}'),
      );
    }
  }
}