
import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/movie.dart';
import '../services/movie_service.dart';

class MovieProvider extends ChangeNotifier {
  final MovieService _service = MovieService();

  List<Movie> popularMovies = [];
  List<Movie> nowPlayingMovies = [];
  List<Movie> topRatedMovies = [];
  List<Movie> searchResults = [];
  List<Movie> favorites = [];

  bool isLoading = false;
  bool isSearching = false;

  String? error;
  String? searchError;

  int _searchId = 0;

  Future<void> initialize() async {
    await loadFavorites();
    await loadMovies();
  }

  Future<void> loadMovies() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _service.getPopularMovies(),
        _service.getNowPlayingMovies(),
        _service.getTopRatedMovies(),
      ]);

      popularMovies = results[0];
      nowPlayingMovies = results[1];
      topRatedMovies = results[2];
    } catch (e) {
      error = 'No se pudieron cargar las películas. $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchMovies(String query) async {
    final searchId = ++_searchId;

    searchError = null;

    if (query.trim().isEmpty) {
      searchResults = [];
      isSearching = false;
      notifyListeners();
      return;
    }

    isSearching = true;
    notifyListeners();

    try {
      final results = await _service.searchMovies(query.trim());

      if (searchId != _searchId) return;

      searchResults = results;
    } catch (e) {
      if (searchId != _searchId) return;

      searchError = 'Error al buscar películas.';
    } finally {
      if (searchId == _searchId) {
        isSearching = false;
        notifyListeners();
      }
    }
  }

  bool isFavorite(int id) {
    return favorites.any((movie) => movie.id == id);
  }

  Future<void> toggleFavorite(Movie movie) async {
    if (isFavorite(movie.id)) {
      favorites.removeWhere((item) => item.id == movie.id);
    } else {
      favorites.add(movie);
    }

    notifyListeners();
    await saveFavorites();
  }

  Future<void> saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    final data = favorites
        .map((movie) => jsonEncode(movie.toJson()))
        .toList();

    await prefs.setStringList('favorites', data);
  }

  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    final data = prefs.getStringList('favorites') ?? [];

    favorites = data
        .map((item) => Movie.fromJson(jsonDecode(item)))
        .toList();

    notifyListeners();
  }
}
