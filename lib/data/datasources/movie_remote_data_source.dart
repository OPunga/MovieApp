import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:movieapp/domain/entities/movie.dart';
import 'package:movieapp/domain/entities/video.dart';
import 'package:movieapp/domain/entities/watch_provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class MovieRemoteDataSource {
  final upcoming =
      "https://api.themoviedb.org/3/movie/upcoming?api_key=$dotenv.env['apiKey']";
  final popular = "https://api.themoviedb.org/3/movie/popular?api_key=$dotenv.env['apiKey']";
  final topRated =
      "https://api.themoviedb.org/3/movie/top_rated?api_key=$dotenv.env['apiKey']";

  Future<List<Movie>> getUpcomingMovies() async {
    // Implementation to fetch upcoming movies
    final response = await http.get(Uri.parse(upcoming));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body)['results'];
      return data.map((movie) => Movie.fromJson(movie)).toList();
    } else {
      throw Exception('Failed to load upcoming movies');
    }
  }

  Future<List<Movie>> getPopularMovies() async {
    // Implementation to fetch popular movies
    final response = await http.get(Uri.parse(popular));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body)['results'];
      return data.map((movie) => Movie.fromJson(movie)).toList();
    } else {
      throw Exception('Failed to load popular movies');
    }
  }

  Future<List<Movie>> getTopRatedMovies() async {
    // Implementation to fetch top-rated movies
    final response = await http.get(Uri.parse(topRated));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body)['results'];
      return data.map((movie) => Movie.fromJson(movie)).toList();
    } else {
      throw Exception('Failed to load top-rated movies');
    }
  }

  Future<List<Video>> getMovieVideos(int movieId) async {
    final url =
        "https://api.themoviedb.org/3/movie/$movieId/videos?api_key=$dotenv.env['apiKey']";
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body)['results'];
      return data.map((video) => Video.fromJson(video)).toList();
    } else {
      throw Exception('Failed to load movie videos');
    }
  }

  Future<List<WatchProvider>> getMovieWatchProviders(int movieId) async {
    final url =
        "https://api.themoviedb.org/3/movie/$movieId/watch/providers?api_key=$dotenv.env['apiKey']";
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final results = data['results'] as Map<String, dynamic>;
      // Try to get providers for US first, then any available region
      final regionData = results['US'] ?? results.values.first;
      if (regionData != null && regionData['free'] != null) {
        final List<dynamic> freeProviders = regionData['free'];
        return freeProviders
            .map((provider) => WatchProvider.fromJson(provider))
            .toList();
      }
      return [];
    } else {
      throw Exception('Failed to load watch providers');
    }
  }
}
