import 'package:dio/dio.dart';

import '../models/feature.dart';
import '../network/api_constants.dart';
import '../network/api_response.dart';
import '../network/dio_client.dart';

class FeatureApiService {
  final Dio _dio = DioClient.instance.dio;

  /// Get all features
  Future<List<Feature>> getFeatures() async {
    try {
      final response = await _dio.get(ApiConstants.features);
      final apiResponse = ApiResponse.fromDioData(response.data);
      final List<dynamic>? list = apiResponse.data as List<dynamic>?;
      if (list == null) {
        throw const ApiException('Failed to fetch features: no data returned');
      }
      return list
          .map((e) => Feature.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw const ApiException('Failed to fetch features');
    }
  }

  /// Get a single feature by ID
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
    required bool isActive,
    String? imageUrl,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.features,
        data: {
          'title': title,
          'description': description,
          'is_active': isActive,
          if (imageUrl?.isNotEmpty ?? false) 'image_url': imageUrl,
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

  /// Update a feature
  Future<Feature> updateFeature({
    required String id,
    String? title,
    String? description,
    bool? isActive,
    String? imageUrl,
  }) async {
    try {
      final response = await _dio.patch(
        '${ApiConstants.features}/$id',
        data: {
          if (title?.isNotEmpty ?? false) 'title': title,
          if (description?.isNotEmpty ?? false) 'description': description,
          if (isActive != null) 'is_active': isActive,
          if (imageUrl?.isNotEmpty ?? false) 'image_url': imageUrl,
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
      await _dio.delete('${ApiConstants.features}/$id');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw const ApiException('Failed to delete feature');
    }
  }
}
