import 'package:dio/dio.dart';

import '../models/plan.dart';
import '../models/plan_feature.dart';
import '../network/api_constants.dart';
import '../network/api_response.dart';
import '../network/dio_client.dart';

class PlanApiService {
  final Dio _dio = DioClient.instance.dio;

  /// `GET /plan?status=active|discountinued` (admin only).
  Future<List<Plan>> getPlans({String status = 'active'}) async {
    final response = await _dio.get(
      ApiConstants.plans,
      queryParameters: {'status': status},
    );
    final apiResponse = ApiResponse.fromDioData(response.data);
    final list = apiResponse.data;
    if (list is! List) {
      throw const ApiException('Unexpected response: plan list missing.');
    }
    return list
        .whereType<Map>()
        .map((e) => Plan.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// `POST /plan` (admin only).
  Future<Plan> createPlan({
    required String name,
    required double priceAmount,
    required String benefit,
    required String status,
    required String planBillingType,
  }) async {
    final response = await _dio.post(
      ApiConstants.plans,
      data: {
        'name': name,
        'price_amount': priceAmount,
        'benefit': benefit,
        'status': status,
        'plan_billing_type': planBillingType,
      },
    );
    final apiResponse = ApiResponse.fromDioData(response.data);
    final data = apiResponse.data;
    if (data is! Map) {
      throw const ApiException('Unexpected response: plan data missing.');
    }
    return Plan.fromJson(Map<String, dynamic>.from(data));
  }

  /// `PATCH /plan` (admin only). The id is part of the body.
  Future<void> updatePlan({
    required int id,
    double? priceAmount,
    String? benefit,
    String? status,
  }) async {
    if (priceAmount == null && benefit == null && status == null) {
      throw const ApiException('Nothing to update.');
    }
    final payload = <String, dynamic>{'id': id};
    if (priceAmount != null) payload['price_amount'] = priceAmount;
    if (benefit != null) payload['benefit'] = benefit;
    if (status != null) payload['status'] = status;
    await _dio.patch(ApiConstants.plans, data: payload);
  }

  /// `DELETE /plan/{plan_id}` (admin only).
  Future<void> deletePlan(int id) async {
    await _dio.delete(ApiConstants.planById(id));
  }

  /// `GET /plan/feature` (admin only).
  ///
  /// Returns plans grouped with their attached features. Plans without any
  /// attached feature are omitted by the backend.
  Future<List<PlanWithFeatures>> getPlanFeatures({
    String? planStatus,
    String? billingType,
  }) async {
    final params = <String, dynamic>{};
    if (planStatus != null) params['plan_status'] = planStatus;
    if (billingType != null) params['billing_type'] = billingType;
    final response = await _dio.get(
      ApiConstants.planFeatures,
      queryParameters: params.isEmpty ? null : params,
    );
    final apiResponse = ApiResponse.fromDioData(response.data);
    final list = apiResponse.data;
    if (list is! List) {
      throw const ApiException(
        'Unexpected response: plan feature list missing.',
      );
    }
    return list
        .whereType<Map>()
        .map((e) => PlanWithFeatures.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// `POST /plan/feature` (admin only).
  Future<PlanFeature> addFeatureToPlan({
    required int planId,
    required int featureId,
    required int usageLimit,
  }) async {
    final response = await _dio.post(
      ApiConstants.planFeatures,
      data: {
        'plan_id': planId,
        'feature_id': featureId,
        'usage_limit': usageLimit,
      },
    );
    final apiResponse = ApiResponse.fromDioData(response.data);
    final data = apiResponse.data;
    if (data is! Map) {
      throw const ApiException('Unexpected response: plan feature missing.');
    }
    return PlanFeature.fromJson(Map<String, dynamic>.from(data));
  }

  /// `DELETE /plan/feature/{plan_feature_id}` (admin only).
  Future<void> removeFeatureFromPlan(int planFeatureId) async {
    await _dio.delete(ApiConstants.planFeatureById(planFeatureId));
  }
}
