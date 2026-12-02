
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'package:myanime_1/anime.dart';
import 'package:myanime_1/api_exception.dart';
import 'package:myanime_1/api_client.dart';

class AnimePage {
  final List<Anime> animes;
  final String? nextUrl;

  const AnimePage({
    required this.animes,
    required this.nextUrl,
  });

  bool get hasNext => nextUrl != null && nextUrl!.isNotEmpty;
}

class AnimeService {
  static const int pageSize = 20;

  static const String animeFields =
      'canonicalTitle,synopsis,averageRating,episodeCount,coverImage,posterImage';

  static Future<AnimePage> getAllData({
    int offset = 0,
    String? nextUrl,
    String? status,
  }) async {
    try {
      late Response response;

      if (nextUrl != null && nextUrl.isNotEmpty) {
        final baseUri = Uri.parse(ApiClient.dio.options.baseUrl);
        final nextUri = baseUri.resolve(nextUrl);

        final updatedUri = nextUri.replace(
          queryParameters: {
            ...nextUri.queryParameters,
            'fields[anime]': animeFields,
            ...?status == null
                ? null
                : {'filter[status]': status},
          },
        );

        response = await ApiClient.dio.getUri(updatedUri);
      } else {
        response = await ApiClient.dio.get(
          '/anime',
          queryParameters: {
            'page[limit]': pageSize,
            'page[offset]': offset,
            'fields[anime]': animeFields,
            ...?status == null
                ? null
                : {'filter[status]': status},
          },
        );
      }

      return _parseResponse(response);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      debugPrint('Failed to read anime data: $e');
      throw const ApiException('Failed to read data from the server.');
    }
  }

  static Future<AnimePage> searchAnime({
    required String query,
  }) async {
    try {
      final response = await ApiClient.dio.get(
        '/anime',
        queryParameters: {
          'filter[text]': query,
          'page[limit]': pageSize,
          'fields[anime]': animeFields,
        },
      );

      return _parseResponse(response);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      debugPrint('Failed to search anime: $e');
      throw const ApiException('Failed to read data from the server.');
    }
  }

  static Future<List<Anime>> getFavorites(
    List<String> favoriteIds,
  ) async {
    if (favoriteIds.isEmpty) {
      return [];
    }

    try {
      final response = await ApiClient.dio.get(
        '/anime',
        queryParameters: {
          'filter[id]': favoriteIds.join(','),
          'fields[anime]': animeFields,
          'page[limit]': pageSize,
        },
      );

      return _parseResponse(response).animes;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      debugPrint('Failed to load favorites: $e');
      throw const ApiException('Failed to read favorites from the server.');
    }
  }

  static AnimePage _parseResponse(Response response) {
    final responseData = response.data;

    if (responseData is! Map || responseData['data'] is! List) {
      throw const FormatException('Invalid API response');
    }

    final data = responseData['data'] as List;

    final links = responseData['links'];
    final next = links is Map ? links['next'] : null;

    final List<Anime> animes = [];

    for (final item in data) {
      try {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('Invalid anime data');
        }

        animes.add(Anime.fromJson(item));
      } catch (e) {
        debugPrint('Skipping malformed anime: $e');
      }
    }

    return AnimePage(
      animes: animes,
      nextUrl: next is String && next.isNotEmpty ? next : null,
    );
  }
}
