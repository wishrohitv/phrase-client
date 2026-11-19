import 'package:dio/dio.dart';

import '../models/plan.dart';
import '../models/plan_feature.dart';
import '../network/api_constants.dart';
import '../network/api_response.dart';
import '../network/dio_client.dart';

class PlanApiService {
  final Dio _dio = DioClient.instance.dio;

  /// List all plans
  Future<List<Plan>> getPlans() async {
    try {
      final response = await _dio.get(ApiConstants.plans);
      final apiResponse = ApiResponse.fromDioData(response.data);
      final list = apiResponse.data is List ? apiResponse.data as List : [];
      return list.map((e) => Plan.fromJson(e as Map<String, dynamic>)).toList();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw const ApiException('Failed to fetch plans');
    }
  }

  /// Get plan by ID
  Future<Plan> getPlanById(String id) async {
    try {
      final response = await _dio.get(ApiConstants.planById(id));
      final apiResponse = ApiResponse.fromDioData(response.data);
      final data = apiResponse.data;
      if (data is! Map<String, dynamic>) {
        throw const ApiException(
          'Unexpected response: plan data is not a valid object',
        );
      }
      return Plan.fromJson(data);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw const ApiException('Failed to fetch plan');
    }
  }

  /// Create a new plan
  Future<Plan> createPlan({
    required String name,
    required double price,
    required String description,
    required List<String> features,
    bool isActive = true,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.plans,
        data: {
          'name': name,
          'price': price,
          'description': description,
          'features': features,
          'is_active': isActive,
        },
      );
      final apiResponse = ApiResponse.fromDioData(response.data);
      final data = apiResponse.data;
      if (data is! Map<String, dynamic>) {
        throw const ApiException(
          'Unexpected response: plan data is not a valid object',
        );
      }
      return Plan.fromJson(data);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw const ApiException('Failed to create plan');
    }
  }

  /// Update an existing plan
  Future<Plan> updatePlan({
    required String id,
    String? name,
    double? price,
    String? description,
    List<String>? features,
    bool? isActive,
  }) async {
    try {
      final response = await _dio.patch(
        ApiConstants.planById(id),
        data: {
          if (name != null) 'name': name,
          if (price != null) 'price': price,
          if (description != null) 'description': description,
          if (features != null) 'features': features,
          if (isActive != null) 'is_active': isActive,
        },
      );
      final apiResponse = ApiResponse.fromDioData(response.data);
      final data = apiResponse.data;
      if (data is! Map<String, dynamic>) {
        throw const ApiException(
          'Unexpected response: plan data is not a valid object',
        );
      }
      return Plan.fromJson(data);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw const ApiException('Failed to update plan');
    }
  }

  /// List all features in a plan
  Future<List<PlanFeature>> getPlanFeatures(String planId) async {
    try {
      final response = await _dio.get(ApiConstants.planFeatures);
      final apiResponse = ApiResponse.fromDioData(response.data);
      final list = apiResponse.data is List ? apiResponse.data as List : [];
      return list
          .map((e) => PlanFeature.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw const ApiException('Failed to fetch plan features');
    }
  }

  /// Add a feature to a plan
  Future<PlanFeature> addFeatureToPlan(String planId, String featureId) async {
    try {
      final response = await _dio.post(
        ApiConstants.planFeatures,
        data: {'plan_id': planId, 'feature_id': featureId},
      );
      final apiResponse = ApiResponse.fromDioData(response.data);
      final data = apiResponse.data;
      if (data is! Map<String, dynamic>) {
        throw const ApiException(
          'Unexpected response: plan feature data is not a valid object',
        );
      }
      return PlanFeature.fromJson(data);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw const ApiException('Failed to add feature to plan');
    }
  }

  /// Remove a feature from a plan
  Future<void> removeFeatureFromPlan(String planId, String featureId) async {
    try {
      await _dio.delete('${ApiConstants.planFeatures}/$planId/$featureId');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw const ApiException('Failed to remove feature from plan');
    }
  }

  /// Delete a plan
  Future<void> deletePlan(String id) async {
    try {
      await _dio.delete(ApiConstants.planById(id));
    } on ApiException {
      rethrow;
    } catch (e) {
      throw const ApiException('Failed to delete plan');
    }
  }
}
