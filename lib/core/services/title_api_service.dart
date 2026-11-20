import 'package:dio/dio.dart';

import '../models/title/title.dart';
import '../models/translation.dart';
import '../network/api_constants.dart';
import '../network/api_response.dart';
import '../network/dio_client.dart';

class TitleApiService {
  final Dio _dio = DioClient.instance.dio;

  /// `GET /title/discover`
  ///
  /// [discoverType]: `popular` | `latest`
  /// [featureType]: `movie` | `tvshow`
  /// [languageCode]: language code (`en`, `hi`, …) or `all`
  Future<List<Title>> discover({
    String discoverType = 'popular',
    String featureType = 'movie',
    String languageCode = 'all',
  }) async {
    final response = await _dio.get(
      ApiConstants.titleDiscover,
      queryParameters: {
        'discover_type': discoverType,
        'feature_type': featureType,
        'language_code': languageCode,
      },
    );
    final data = ApiResponse.fromDioData(response.data).data;
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((e) => Title.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// `GET /title/search`
  ///
  /// At least one of [query], [featureId], [imdbId], [tmdbId] is required.
  /// [query] must be at least 3 characters.
  Future<List<Title>> search({
    String? query,
    String? type,
    int? featureId,
    String? imdbId,
    String? tmdbId,
    int? year,
    bool fullSearch = false,
    String queryMatch = 'start',
  }) async {
    final trimmedQuery = query?.trim();
    final hasQuery = trimmedQuery != null && trimmedQuery.isNotEmpty;
    if (!hasQuery && featureId == null && imdbId == null && tmdbId == null) {
      return const [];
    }
    if (hasQuery && trimmedQuery.length < 3) {
      return const [];
    }

    final params = <String, dynamic>{};
    if (featureId != null) {
      params['feature_id'] = featureId;
    } else if (imdbId != null && imdbId.isNotEmpty) {
      params['imdb_id'] = imdbId;
    } else if (tmdbId != null && tmdbId.isNotEmpty) {
      params['tmdb_id'] = tmdbId;
    } else if (hasQuery) {
      params['query'] = trimmedQuery;
      params['query_match'] = queryMatch;
      if (type != null && type.isNotEmpty) params['type'] = type;
      if (year != null) params['year'] = year;
      params['full_search'] = fullSearch;
    }

    final response = await _dio.get(
      ApiConstants.titleSearch,
      queryParameters: params,
    );
    final data = ApiResponse.fromDioData(response.data).data;
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((e) => Title.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// `GET /title/{imdb_id}?language=<code>`
  ///
  /// Returns the LLM-extracted phrases/words for the requested subtitle
  /// language. First call may take a while — the backend downloads and
  /// processes the subtitle on demand.
  Future<List<Translation>> getTranslations(
    String imdbId,
    String language,
  ) async {
    final response = await _dio.get(
      ApiConstants.titleImdbId(imdbId),
      queryParameters: {
        'language': language,
        // Kept for forward compatibility with the documented parameter name.
        'language_code': language,
      },
      options: Options(receiveTimeout: const Duration(minutes: 5)),
    );
    final data = ApiResponse.fromDioData(response.data).data;
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((e) => Translation.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
