import 'package:dio/dio.dart';

import '../models/user.dart';
import '../network/api_constants.dart';
import '../network/api_response.dart';
import '../network/dio_client.dart';

class UserApiService {
  final Dio _dio = DioClient.instance.dio;

  /// Get current user profile
  Future<User> getProfile() async {
    try {
      final response = await _dio.get(ApiConstants.userProfile);
      final apiResponse = ApiResponse.fromDioData(response.data);
      final data = apiResponse.data;
      if (data is! Map<String, dynamic>) {
        throw const ApiException(
          'Unexpected response: user data is not a valid object',
        );
      }
      return User.fromJson(data);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw const ApiException('Failed to fetch user profile');
    }
  }

  /// Get user by ID (admin only)
  Future<User> getUserById(int userId) async {
    try {
      final response = await _dio.get(ApiConstants.userById(userId.toString()));
      final apiResponse = ApiResponse.fromDioData(response.data);
      final data = apiResponse.data;
      if (data is! Map<String, dynamic>) {
        throw const ApiException(
          'Unexpected response: user data is not a valid object',
        );
      }
      return User.fromJson(data);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw const ApiException('Failed to fetch user by ID');
    }
  }

  /// Update user profile
  Future<User> updateProfile({String? name}) async {
    try {
      final response = await _dio.patch(
        ApiConstants.userProfile,
        data: {'name': name},
      );
      final apiResponse = ApiResponse.fromDioData(response.data);
      final data = apiResponse.data;
      if (data is! Map<String, dynamic>) {
        throw const ApiException(
          'Unexpected response: user data is not a valid object',
        );
      }
      return User.fromJson(data);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw const ApiException('Failed to update user profile');
    }
  }

  /// Delete user account
  Future<void> deleteAccount() async {
    try {
      await _dio.delete(ApiConstants.userProfile);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw const ApiException('Failed to delete user account');
    }
  }
}
