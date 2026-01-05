import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart';
import 'package:news_app/core/constants/api_response_type.dart';
import 'package:news_app/core/services/api_svc.dart';
import 'package:news_app/core/utiils/api_routes.dart';
import 'package:news_app/models/category/categoryModel.dart';

class HomeHelper {
  Future<Either<Failure, Success<List<CategoryModel>>>>
  fetchCategoriesWithCounts(BuildContext context) async {
    try { 
      final categories = CategoryModel.getCategories();
      final updatedCategories = <CategoryModel>[];
 
      for (var category in categories) {
        try {
          final count = await _fetchCategoryArticleCount(
            context,
            category.categoryId,
          );
 
          final updatedCategory = CategoryModel(
            categoryId: category.categoryId,
            displayName: category.displayName,
            icon: category.icon,
            color: category.color,
            articleCount: count,
            imagePath: category.imagePath,
          );

          updatedCategories.add(updatedCategory);
        } catch (e) { 
          updatedCategories.add(category);
        }
      }
 
      return Right(Success(data: updatedCategories));
    } on SocketException {
      return Left(
        Failure(
          errorMsg:
              'No internet connection. Please check your network and try again.',
        ),
      );
    } catch (e) { 
      return Left(
        Failure(errorMsg: 'Failed to load categories: ${e.toString()}'),
      );
    }
  }
 
  Future<int> _fetchCategoryArticleCount(
    BuildContext context,
    String category,
  ) async {
    try {
      final response = await ApiService.instance.get(
        '${ApiRoutes.topHeadlines}?category=$category&country=us&pageSize=1&apiKey=${ApiRoutes.apiKey}',
        context,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final totalResults = data['totalResults'] as int? ?? 0;
        return totalResults;
      } else if (response.statusCode == 426) { 
        return 0;
      } else { 
        return 0;
      }
    } catch (e) { 
      return 0;
    }
  }
}
