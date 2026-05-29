import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_constants.dart';
import '../models/movie_details_model.dart';
import '../models/movie_model.dart';
import '../../features/trailer/models/movie_trailer_model.dart';

class TmdbApiService {
  const TmdbApiService();

  Map<String, String> get _headers {
    return {
      'Authorization': 'Bearer ${ApiConstants.tmdbAccessToken}',
      'accept': 'application/json',
    };
  }

  Future<List<MovieModel>> getTrendingMovies({int page = 1}) async {
    final uri = Uri.parse(
      '${ApiConstants.tmdbBaseUrl}/trending/movie/day?language=en-US&page=$page',
    );

    final response = await http.get(uri, headers: _headers);

    if (response.statusCode != 200) {
      throw Exception('Failed to load trending movies: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final results = data['results'] as List<dynamic>;

    return results
        .map((movie) => MovieModel.fromJson(movie as Map<String, dynamic>))
        .toList();
  }

  Future<List<MovieModel>> getPopularMovies({int page = 1}) async {
    final uri = Uri.parse(
      '${ApiConstants.tmdbBaseUrl}/movie/popular?language=en-US&page=$page',
    );

    final response = await http.get(uri, headers: _headers);

    if (response.statusCode != 200) {
      throw Exception('Failed to load popular movies: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final results = data['results'] as List<dynamic>;

    return results
        .map((movie) => MovieModel.fromJson(movie as Map<String, dynamic>))
        .toList();
  }

  Future<List<MovieModel>> searchMovies({
    required String query,
    int page = 1,
  }) async {
    final uri = Uri.parse(
      '${ApiConstants.tmdbBaseUrl}/search/movie?query=${Uri.encodeQueryComponent(query)}&language=en-US&page=$page',
    );

    final response = await http.get(uri, headers: _headers);

    if (response.statusCode != 200) {
      throw Exception('Failed to search movies: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final results = data['results'] as List<dynamic>;

    return results
        .map((movie) => MovieModel.fromJson(movie as Map<String, dynamic>))
        .toList();
  }

  Future<MovieDetailsModel> getMovieDetails(int movieId) async {
    final uri = Uri.parse(
      '${ApiConstants.tmdbBaseUrl}/movie/$movieId?append_to_response=release_dates&language=en-US',
    );

    final response = await http.get(uri, headers: _headers);

    if (response.statusCode != 200) {
      throw Exception('Failed to load movie details: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return MovieDetailsModel.fromJson(data);
  }

  Future<MovieTrailerModel?> getMovieTrailer(int movieId) async {
    final uri = Uri.parse(
      '${ApiConstants.tmdbBaseUrl}/movie/$movieId/videos?language=en-US',
    );

    final response = await http.get(uri, headers: _headers);

    if (response.statusCode != 200) {
      throw Exception('Failed to load movie trailer: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final results = (data['results'] as List<dynamic>? ?? const [])
        .map((item) => MovieTrailerModel.fromJson(item as Map<String, dynamic>))
        .where(
          (video) =>
              video.site.toLowerCase() == 'youtube' && video.key.isNotEmpty,
        )
        .toList();

    if (results.isEmpty) return null;

    MovieTrailerModel? pickTrailer({
      required bool official,
      required Set<String> types,
    }) {
      for (final video in results) {
        if (video.official == official &&
            types.contains(video.type.toLowerCase())) {
          return video;
        }
      }
      return null;
    }

    return pickTrailer(official: true, types: {'trailer'}) ??
        pickTrailer(official: false, types: {'trailer'}) ??
        pickTrailer(official: true, types: {'teaser'}) ??
        pickTrailer(official: false, types: {'teaser'}) ??
        results.first;
  }
}
