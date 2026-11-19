import 'package:dio/dio.dart';

import '../models/feature.dart';
import '../network/api_constants.dart';
import '../network/api_response.dart';
import '../network/dio_client.dart';

class FeatureApiService {
  final Dio _dio = DioClient.instance.dio;

  /// List all features
  Future<List<Feature>> getFeatures() async {
    try {
      final response = await _dio.get(ApiConstants.features);
      final apiResponse = ApiResponse.fromDioData(response.data);
      final list = apiResponse.data is List ? apiResponse.data as List : [];
      return list
          .map((e) => Feature.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw const ApiException('Failed to fetch features');
    }
  }

  /// Get feature by ID
  Future<Feature> getFeatureById(String id) async {
    try {
      final response = await _dio.get(ApiConstants.featureById(id));
      final apiResponse = ApiResponse.fromDioData(response.data);
      final data = apiResponse.data;
      if (data is! Map<String, dynamic>) {
        throw const ApiException(
          'Unexpected response: feature data is not a valid object',
        );
      }
      return Feature.fromJson(data);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw const ApiException('Failed to fetch feature');
    }
  }

  /// Create a new feature
  Future<Feature> createFeature({
    required String title,
    required String description,
    bool isActive = true,
    String? imageUrl,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.features,
        data: {
          'title': title,
          'description': description,
          'is_active': isActive,
          if (imageUrl != null) 'image_url': imageUrl,
        },
      );
      final apiResponse = ApiResponse.fromDioData(response.data);
      final data = apiResponse.data;
      if (data is! Map<String, dynamic>) {
        throw const ApiException(
          'Unexpected response: feature data is not a valid object',
        );
      }
      return Feature.fromJson(data);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw const ApiException('Failed to create feature');
    }
  }

  /// Update an existing feature
  Future<Feature> updateFeature({
    required String id,
    String? title,
    String? description,
    bool? isActive,
    String? imageUrl,
  }) async {
    try {
      final response = await _dio.patch(
        ApiConstants.featureById(id),
        data: {
          if (title != null) 'title': title,
          if (description != null) 'description': description,
          if (isActive != null) 'is_active': isActive,
          if (imageUrl != null) 'image_url': imageUrl,
        },
      );
      final apiResponse = ApiResponse.fromDioData(response.data);
      final data = apiResponse.data;
      if (data is! Map<String, dynamic>) {
        throw const ApiException(
          'Unexpected response: feature data is not a valid object',
        );
      }
      return Feature.fromJson(data);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw const ApiException('Failed to update feature');
    }
  }

  /// Delete a feature
  Future<void> deleteFeature(String id) async {
    try {
      await _dio.delete(ApiConstants.featureById(id));
    } on ApiException {
      rethrow;
    } catch (e) {
      throw const ApiException('Failed to delete feature');
    }
  }
}
