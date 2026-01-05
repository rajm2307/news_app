import 'package:flutter/material.dart';

class CategoryModel {
  final String categoryId;
  final String displayName;
  final IconData icon;
  final Color color;
  final int articleCount;
  final String imagePath;

  CategoryModel({
    required this.categoryId,
    required this.displayName,
    required this.icon,
    required this.color,
    this.articleCount = 0,
    this.imagePath = '',
  });
 
  static List<CategoryModel> getCategories() {
    return [
      CategoryModel(
        categoryId: 'general',
        displayName: 'General',
        imagePath: 'assets/jpg/general.jpg',
        icon: Icons.newspaper,
        color: const Color(0xFF667eea),
      ),
      CategoryModel(
        categoryId: 'business',
        displayName: 'Business',
        imagePath: 'assets/jpg/business.jpg',
        icon: Icons.business_center,
        color: const Color(0xFF4CAF50),
      ),
      CategoryModel(
        categoryId: 'technology',
        displayName: 'Technology',
        imagePath: 'assets/jpg/technology.jpg',
        icon: Icons.computer,
        color: const Color(0xFF2196F3),
      ),
      CategoryModel(
        categoryId: 'entertainment',
        displayName: 'Entertainment',
        imagePath: 'assets/jpg/entertainment.jpg',
        icon: Icons.movie,
        color: const Color(0xFFE91E63),
      ),
      CategoryModel(
        categoryId: 'health',
        displayName: 'Health',
        imagePath: 'assets/jpg/health.jpg',
        icon: Icons.local_hospital,
        color: const Color(0xFFFF5722),
      ),
      CategoryModel(
        categoryId: 'science',
        displayName: 'Science',
        imagePath: 'assets/jpg/science.jpg',
        icon: Icons.science,
        color: const Color(0xFF9C27B0),
      ),
      CategoryModel(
        categoryId: 'sports',
        displayName: 'Sports',
        imagePath: 'assets/jpg/sports.jpg',
        icon: Icons.sports_soccer,
        color: const Color(0xFFFF9800),
      ),
    ];
  }
 
  CategoryModel copyWith({
    String? categoryId,
    String? displayName,
    IconData? icon,
    Color? color,
    int? articleCount,
    String? imagePath,
  }) {
    return CategoryModel(
      categoryId: categoryId ?? this.categoryId,
      displayName: displayName ?? this.displayName,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      articleCount: articleCount ?? this.articleCount,
      imagePath: imagePath ?? this.imagePath,
    );
  }
 
  // Map<String, dynamic> toJson() {
  //   return {
  //     'categoryId': categoryId,
  //     'displayName': displayName,
  //     'articleCount': articleCount,
  //   };
  // }
 
  // factory CategoryModel.fromJson(Map<String, dynamic> json) {
  //   // Map categoryId to icon and color
  //   final categories = getCategories();
  //   final matchingCategory = categories.firstWhere(
  //     (cat) => cat.categoryId == json['categoryId'],
  //     orElse: () => categories[0],
  //   );

  //   return CategoryModel(
  //     categoryId: json['categoryId'] ?? 'general',
  //     displayName: json['displayName'] ?? 'General',
  //     icon: matchingCategory.icon,
  //     color: matchingCategory.color,
  //     articleCount: json['articleCount'] ?? 0,
  //   );
  // }
}
