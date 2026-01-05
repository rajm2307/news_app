import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:news_app/core/utiils/api_routes.dart';
import 'package:news_app/core/utiils/utils.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path/path.dart' as p;

class ApiService {
  ApiService._();

  static final ApiService instance = ApiService._();

  static const String _baseUrl = ApiRoutes.baseUrl;
  static const String _refreshTokenUrl = "$_baseUrl/auth/refresh-token";

  Future<String?> _getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString('accessToken');

    // return prefs.getString(CacheConstant.accessToken);
  }

  Future<String?> _getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(CacheConstant.refreshToken);
  }

  Future<void> _setAccessToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(CacheConstant.accessToken, token);
  }

  Future<void> _setRefreshToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(CacheConstant.refreshToken, token);
  }

  Future<void> _refreshAccessToken(BuildContext context) async {
    final refreshToken = await _getRefreshToken();
    final accessToken = await _getAccessToken();
    if (refreshToken == null) {
      // _navigateToLogin(context);
      return;
      // throw Exception("Refresh token is missing");
    }

    final response = await http.post(
      Uri.parse(_refreshTokenUrl),
      body: jsonEncode({'refreshToken': refreshToken}),
      headers: {
        'Content-Type': 'application/json',
        'X-Timestamp': DateTime.now().millisecondsSinceEpoch.toString(),
      },
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final newAccessToken = data['data']['accessToken'];
      final newRefreshToken = data['data']['refreshToken'];

      if (newAccessToken != null) {
        await _setAccessToken(newAccessToken);
        await _setRefreshToken(newRefreshToken);
      } else {
        // _navigateToLogin(context);
        return;
        // throw Exception("Failed to refresh access token");
      }
    } else {
      // _navigateToLogin(context);
      return;
      // throw Exception("Failed to refresh access token");
    }
  }

  Future<http.Response> get(
    String endpoint,
    BuildContext context, {
    Map<String, String>? queryParams,
  }) async {
    String? accessToken = await _getAccessToken();
    Uri uri = Uri.parse(endpoint);
    if (queryParams != null && queryParams.isNotEmpty) {
      uri = uri.replace(queryParameters: queryParams);
    }
    var response = await http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $accessToken',
        'X-Timestamp': DateTime.now().millisecondsSinceEpoch.toString(),
      },
    );

    if (response.statusCode == 401) {
      await _refreshAccessToken(context);
      accessToken = await _getAccessToken();

      response = await http.get(
        uri,
        headers: {'Authorization': 'Bearer $accessToken'},
      );
    }

    return response;
  }

  Future<http.Response> post(
    String endpoint,
    Map<String, dynamic> body,
    BuildContext context,
  ) async {
    String? accessToken = await _getAccessToken();

    var response = await http.post(
      Uri.parse(endpoint),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
        'X-Timestamp': DateTime.now().millisecondsSinceEpoch.toString(),
      },
      body: jsonEncode(body),
    );

    if (response.statusCode == 401) {
      await _refreshAccessToken(context);
      accessToken = await _getAccessToken();

      response = await http.post(
        Uri.parse(endpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: jsonEncode(body),
      );
    }

    return response;
  }

  Future<http.Response> post_form_urlncoded(
    String endpoint,
    Map<String, dynamic> body,
    BuildContext context,
  ) async {
    String? accessToken = await _getAccessToken();

    final encodedBody = body.map(
      (key, value) => MapEntry(key, value.toString()),
    );

    var response = await http.post(
      Uri.parse(endpoint),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'Authorization': 'Bearer $accessToken',
        'X-Timestamp': DateTime.now().millisecondsSinceEpoch.toString(),
      },
      body: encodedBody,
    );

    if (response.statusCode == 401) {
      await _refreshAccessToken(context);
      accessToken = await _getAccessToken();

      response = await http.post(
        Uri.parse(endpoint),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'Authorization': 'Bearer $accessToken',
        },
        body: encodedBody,
      );
    }

    return response;
  }

  Future<http.Response> put(
    String endpoint,
    Map<String, dynamic> body,
    BuildContext context,
  ) async {
    String? accessToken = await _getAccessToken();

    var response = await http.put(
      Uri.parse(endpoint),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
        'X-Timestamp': DateTime.now().millisecondsSinceEpoch.toString(),
      },
      body: jsonEncode(body),
    );

    if (response.statusCode == 401) {
      await _refreshAccessToken(context);
      accessToken = await _getAccessToken();

      response = await http.put(
        Uri.parse(endpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: jsonEncode(body),
      );
    }

    return response;
  }

  Future<http.Response> delete(
    String endpoint,
    BuildContext context, {
    Map? data,
  }) async {
    String? accessToken = await _getAccessToken();
    String? refreshToken = await _getRefreshToken();

    Map<String, String> headers = {
      'Authorization-Access-Token': '$accessToken',
      'Authorization': 'Bearer $accessToken',
      'X-Timestamp': DateTime.now().millisecondsSinceEpoch.toString(),
    };

    if (data != null && data.isNotEmpty) {
      headers['Content-Type'] = 'application/json';
    }

    var response = await http.delete(
      Uri.parse(endpoint),
      body: data != null && data.isNotEmpty ? jsonEncode(data) : null,
      headers: headers,
    );

    if (response.statusCode == 401) {
      await _refreshAccessToken(context);
      accessToken = await _getAccessToken();
      headers['Authorization-Access-Token'] = '$accessToken';
      response = await http.delete(Uri.parse(endpoint), headers: headers);
    }

    return response;
  }

  Future<http.Response> patch(
    String endpoint,
    Map<String, dynamic> body,
    BuildContext context,
  ) async {
    String? accessToken = await _getAccessToken();

    var response = await http.patch(
      Uri.parse(endpoint),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
        'X-Timestamp': DateTime.now().millisecondsSinceEpoch.toString(),
      },
      body: jsonEncode(body),
    );

    if (response.statusCode == 401) {
      await _refreshAccessToken(context);
      accessToken = await _getAccessToken();

      response = await http.patch(
        Uri.parse(endpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: jsonEncode(body),
      );
    }

    return response;
  }

  String getMimeType(String filePath) {
    final extension = p.extension(filePath).toLowerCase();

    switch (extension) {
      case '.jpg':
      case '.jpeg':
        return 'image/jpeg';
      case '.png':
        return 'image/png';
      case '.pdf':
        return 'application/pdf';
      default:
        return 'application/octet-stream';
    }
  }

  Future<http.StreamedResponse> multipartPost(
    String endpoint,
    File? file,
    Map<String, String> fields,
    BuildContext context, {
    String fileFieldName = 'profile',
  }) async {
    String? accessToken = await _getAccessToken();

    final uri = Uri.parse(endpoint);
    final request = http.MultipartRequest('POST', uri);

    request.headers['Authorization'] = 'Bearer $accessToken';
    request.headers['X-Timestamp'] =
        DateTime.now().millisecondsSinceEpoch.toString();

    request.fields.addAll(fields);
    if (file != null) {
      final mimeType = getMimeType(file.path);
      // final fileName = DateTime.now().microsecond.toString();
      request.files.add(
        await http.MultipartFile.fromPath(
          fileFieldName,
          file.path,
          filename: p.basename(file.path),
          contentType: MediaType.parse(mimeType),
        ),
      );
    }

    http.StreamedResponse response = await request.send();

    if (response.statusCode == 401) {
      await _refreshAccessToken(context);
      accessToken = await _getAccessToken();

      request.headers['Authorization'] = 'Bearer $accessToken';
      response = await request.send();
    }

    return response;
  }

  Future<String> multipartRequestWithMultipleFiles(
    String endpoint,
    Map<String, File?> files,
    Map<String, dynamic> fields,
    List<Map<String, dynamic>>? variationData,
    List<Map<String, dynamic>>? attributeData,
    Map<String, List<File>> additionalFiles,
    BuildContext context,
  ) async {
    String? accessToken = await _getAccessToken();
    final uri = Uri.parse(endpoint);
    final request = http.MultipartRequest('POST', uri);

    request.headers['Authorization'] = 'Bearer $accessToken';
    request.headers['X-Timestamp'] =
        DateTime.now().millisecondsSinceEpoch.toString();

    request.fields['Content'] = jsonEncode(fields);
    request.fields['VariationData'] = jsonEncode(variationData);
    request.fields['AttributeData'] = jsonEncode(attributeData);

    try {
      if (additionalFiles['galleryImages'] != null &&
          additionalFiles['galleryImages'] is List<File>) {
        List<File> galleryImage = additionalFiles['galleryImages']!;
        for (int i = 0; i < galleryImage.length; i++) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'galleryImages[$i]',
              additionalFiles['galleryImages']![i].path,
            ),
          );
        }
      }

      if (files['thumbnailImage'] != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'thumbnailImage',
            files['thumbnailImage']!.path,
          ),
        );
      }

      if (files['metaImage'] != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'metaImage',
            files['metaImage']!.path,
          ),
        );
      }

      if (files['pdf'] != null) {
        request.files.add(
          await http.MultipartFile.fromPath('pdf', files['pdf']!.path),
        );
      }

      for (int i = 0; i < additionalFiles['variantImages']!.length; i++) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'variation[$i]',
            additionalFiles['variantImages']![i].path,
          ),
        );
      }

      http.StreamedResponse response = await request.send();

      if (response.statusCode == 401) {
        await _refreshAccessToken(context);
        accessToken = await _getAccessToken();
        request.headers['Authorization'] = 'Bearer $accessToken';
        response = await request.send();
      }

      final responseBody = await response.stream.bytesToString();

      return responseBody;
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Network error: $e')));
      print('Exception: $e');
      throw Exception('Network error: $e');
    }
  }

  Future<String> multipartRequestWithMultipleFilesforShopSetting(
    String endpoint,
    File? files,
    Map<String, dynamic>? fields,
    List<File>? additionalFiles,
    BuildContext context,
  ) async {
    String? accessToken = await _getAccessToken();
    final uri = Uri.parse(endpoint);
    final request = http.MultipartRequest('POST', uri);

    request.headers['Authorization'] = 'Bearer $accessToken';
    request.headers['X-Timestamp'] =
        DateTime.now().millisecondsSinceEpoch.toString();

    request.fields['Content'] = jsonEncode(fields);

    try {
      if (additionalFiles != null) {
        List<File> bannerImages = additionalFiles;
        for (int i = 0; i < bannerImages.length; i++) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'bannerImages[$i]',
              additionalFiles[i].path,
            ),
          );
        }
      }

      if (files != null) {
        request.files.add(
          await http.MultipartFile.fromPath('shopLogo', files.path),
        );
      }

      http.StreamedResponse response = await request.send();

      if (response.statusCode == 401) {
        await _refreshAccessToken(context);
        accessToken = await _getAccessToken();
        request.headers['Authorization'] = 'Bearer $accessToken';
        response = await request.send();
      }

      final responseBody = await response.stream.bytesToString();

      return responseBody;
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Network error: $e')));
      print('Exception: $e');
      throw Exception('Network error: $e');
    }
  }
}
