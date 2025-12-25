import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:movie_app/Data/Model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MovieService {
  static const String _apiKey = 'fd3c0197fd2fa5f10b05aaa5ee16503f';
  static const String _baseUrl = 'https://api.themoviedb.org/3';

  Future<List<Movie>> fetchMovies(String category) async {
    final response = await http.get(Uri.parse('$_baseUrl/movie/$category?api_key=$_apiKey'));

    if (response.statusCode == 200) {
      final List<dynamic> results = jsonDecode(response.body)['results'];
      return results.map((json) => Movie.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load movies');
    }
  }

  Future<void> addFavourite(Movie movie) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> favourites = prefs.getStringList('favourites') ?? [];
    if (!favourites.contains(jsonEncode(movie.toJson()))) {
      favourites.add(jsonEncode(movie.toJson()));
    }
    await prefs.setStringList('favourites', favourites);
  }

  Future<void> removeFavourite(Movie movie) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> favourites = prefs.getStringList('favourites') ?? [];
    favourites.remove(jsonEncode(movie.toJson()));
    await prefs.setStringList('favourites', favourites);
  }

  Future<List<Movie>> fetchFavourites() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> favourites = prefs.getStringList('favourites') ?? [];
    return favourites.map((movieStr) => Movie.fromJson(jsonDecode(movieStr))).toList();
  }

  Future<String?> fetchTrailer(int movieId) async {
    final response = await http.get(Uri.parse('$_baseUrl/movie/$movieId/videos?api_key=$_apiKey'));
    if (response.statusCode == 200) {
      final List<dynamic> results = jsonDecode(response.body)['results'];
      if (results.isNotEmpty) {
        return results.first['key'];
      }
    }
    return null;
  }
}
