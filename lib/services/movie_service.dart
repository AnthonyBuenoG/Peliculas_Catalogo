
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/movie.dart';

class MovieService {
  static const String _apiKey = 'c9dd1a1f3985b0a0d4d63ae1e8e3ffa0';
  static const String _baseUrl =
      'https://api.themoviedb.org/3';

  Future<List<Movie>> _getMovies(
    String endpoint, {
    Map<String, String> params = const {},
  }) async {
    final url = Uri.parse('$_baseUrl$endpoint').replace(
      queryParameters: {
        'api_key': _apiKey,
        'language': 'es-MX',
        'page': '1',
        ...params,
      },
    );

    final response = await http
        .get(url)
        .timeout(const Duration(seconds: 20));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List results = data['results'];

      return results
          .map((movie) => Movie.fromJson(movie))
          .toList();
    } else {
      throw Exception(
        'Error al obtener películas: ${response.statusCode}',
      );
    }
  }

  Future<List<Movie>> getPopularMovies() {
    return _getMovies('/movie/popular');
  }

  Future<List<Movie>> getNowPlayingMovies() {
    return _getMovies('/movie/now_playing');
  }

  Future<List<Movie>> getTopRatedMovies() {
    return _getMovies('/movie/top_rated');
  }

  Future<List<Movie>> searchMovies(String query) {
    return _getMovies(
      '/search/movie',
      params: {'query': query},
    );
  }
}
