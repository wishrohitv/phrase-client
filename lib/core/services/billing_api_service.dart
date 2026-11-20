import 'package:dio/dio.dart';

import '../models/plan_feature.dart';
import '../network/api_constants.dart';
import '../network/api_response.dart';
import '../network/dio_client.dart';

class BillingApiService {
  final Dio _dio = DioClient.instance.dio;

  /// `GET /billing/pricing`
  ///
  /// Public endpoint. Returns a bare list of active plans grouped with their
  /// features (plans without features are omitted by the backend).
  Future<List<PlanWithFeatures>> getPricing() async {
    final response = await _dio.get(ApiConstants.pricing);
    final data = ApiResponse.fromDioData(response.data).data;
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((e) => PlanWithFeatures.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// `POST /billing/checkout` with `{plan_id}`.
  ///
  /// ⚠ Payments are still in development on the backend: the route currently
  /// simulates a purchase and creates an active subscription without taking
  /// money (and does not return the `{data, message}` envelope).
  /// The UI calls this behind a feature flag so users are not misled.
  Future<String> checkout(int planId) async {
    final response = await _dio.post(
      ApiConstants.checkout,
      data: {'plan_id': planId},
    );
    final data = ApiResponse.fromDioData(response.data).data;
    return data?.toString() ?? '';
  }
}
