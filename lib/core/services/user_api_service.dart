import 'package:dio/dio.dart';

import '../models/subscription.dart';
import '../models/user.dart';
import '../network/api_constants.dart';
import '../network/api_response.dart';
import '../network/dio_client.dart';

class UserApiService {
  final Dio _dio = DioClient.instance.dio;

  /// `GET /users/me`
  Future<User> getProfile() async {
    final response = await _dio.get(ApiConstants.usersMe);
    final data = ApiResponse.fromDioData(response.data).data;
    if (data is! Map) {
      throw const ApiException('Unexpected response: profile data missing.');
    }
    return User.fromJson(Map<String, dynamic>.from(data));
  }

  /// `GET /users/subscription`
  ///
  /// The backend returns a bare list when subscriptions exist and a
  /// `Success` payload (`{data: [], message}`) when the list is empty.
  Future<List<Subscription>> getSubscriptions() async {
    final response = await _dio.get(ApiConstants.userSubscription);
    final data = ApiResponse.fromDioData(response.data).data;
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((e) => Subscription.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// `GET /users/{user_id}`
  Future<User> getUserById(int userId) async {
    final response = await _dio.get(ApiConstants.userById(userId));
    final data = ApiResponse.fromDioData(response.data).data;
    if (data is! Map) {
      throw const ApiException('Unexpected response: user data missing.');
    }
    return User.fromJson(Map<String, dynamic>.from(data));
  }
}
