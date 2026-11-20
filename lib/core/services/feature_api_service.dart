import 'package:dio/dio.dart';

import '../models/feature.dart';
import '../network/api_constants.dart';
import '../network/api_response.dart';
import '../network/dio_client.dart';

class FeatureApiService {
  final Dio _dio = DioClient.instance.dio;

  /// `GET /feature` (admin only).
  Future<List<Feature>> getFeatures() async {
    final response = await _dio.get(ApiConstants.features);
    final apiResponse = ApiResponse.fromDioData(response.data);
    final list = apiResponse.data;
    if (list is! List) {
      throw const ApiException('Unexpected response: feature list missing.');
    }
    return list
        .whereType<Map>()
        .map((e) => Feature.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// `POST /feature` (admin only).
  ///
  /// The backend has no update/delete routes for features; a feature is an
  /// immutable catalogue entry that plans reference.
  Future<Feature> createFeature({
    required String name,
    required String description,
    required int quantity,
    required String unit,
  }) async {
    final response = await _dio.post(
      ApiConstants.features,
      data: {
        'name': name,
        'description': description,
        'quantity': quantity,
        'unit': unit,
      },
    );
    final apiResponse = ApiResponse.fromDioData(response.data);
    final data = apiResponse.data;
    if (data is! Map) {
      throw const ApiException('Unexpected response: feature data missing.');
    }
    return Feature.fromJson(Map<String, dynamic>.from(data));
  }
}
