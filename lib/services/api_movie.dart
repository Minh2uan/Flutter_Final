import 'package:dio/dio.dart';
import 'package:flutter_n6/models/movie_credits.dart';
import 'package:flutter_n6/models/movie_detail.dart';
import 'package:flutter_n6/models/movie_videos.dart';
import '../models/movie.dart';

class ApiMovie {
  final Dio _dio = Dio();

  //TMDB: yêu cầu xác thực ->Token đại diện cho app/tài khoản TMDB
  static const String _baseUrl = "https://api.themoviedb.org/3";
  static const String _token = "eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiI2YzhlNTkxZDhhZDI0ZmI2Y2NiMGRhMWE0MDQzZjk4YyIsIm5iZiI6MTc2NjE1OTAxMy41OTMsInN1YiI6IjY5NDU3MmE1MDM1NzJlNjMxZDgxMTkzOSIsInNjb3BlcyI6WyJhcGlfcmVhZCJdLCJ2ZXJzaW9uIjoxfQ.x141s6ckSZeKhGoYV3K0ZrweXm9hz5Hi3BmH4av9uFQ";

  //API lấy phim phổ biến
  Future<Movie?> getPopular({int page = 1}) async {
    try {
      final response = await _dio.get(
        "$_baseUrl/movie/popular",
        queryParameters: {
          "language": "en-US",
          "page": page,
        },
        options: Options(
          headers: {
            "Authorization": "Bearer $_token",
            "accept": "application/json",
          },
        ),
      );

      if (response.statusCode == 200) {
        return Movie.fromJson(response.data);
      }
    } catch (e) {
      print("Popular error: $e");
    }

    return null;
  }

  //API lấy phim có top rated
  Future<Movie?> getTopRated({int page = 1}) async {
    try {
      final response = await _dio.get(
        "$_baseUrl/movie/top_rated",
        queryParameters: {
          "language": "en-US",
          "page": page,
        },
        options: Options(
          headers: {
            "Authorization": "Bearer $_token",
            "accept": "application/json",
          },
        ),
      );

      if (response.statusCode == 200) {
        return Movie.fromJson(response.data);
      }
    } catch (e) {
      print("Top Rated error: $e");
    }

    return null;
  }

  //API lấy phim upcoming
  Future<Movie?> getUpcoming({int page = 1}) async {
    try {
      final response = await _dio.get(
        "$_baseUrl/movie/upcoming",
        queryParameters: {
          "language": "en-US",
          "page": page,
        },
        options: Options(
          headers: {
            "Authorization": "Bearer $_token",
            "accept": "application/json",
          },
        ),
      );

      if (response.statusCode == 200) {
        return Movie.fromJson(response.data);
      }
    } catch (e) {
      print("Upcoming error: $e");
    }

    return null;
  }

  //API Search phim
  Future<Movie> searchMovies(String query) async {
  final response = await _dio.get(
    "$_baseUrl/search/movie",
    queryParameters: {
      "query": query,
      "language": "en-US",
    },
    options: Options(
      headers: {
        "Authorization": "Bearer $_token",
        "accept": "application/json",
      },
    ),
  );

  if (response.statusCode == 200) {
    return Movie.fromJson(response.data);
  }

  throw Exception("Search failed");
}


//API lấy chi tiết phim
Future<MovieDetail?> getMovieDetail(int movieId) async {
  try {
    final response = await _dio.get(
      "$_baseUrl/movie/$movieId",
      queryParameters: {
        "language": "en-US",
      },
      options: Options(
        headers: {
          "Authorization": "Bearer $_token",
          "accept": "application/json",
        },
      ),
    );

    if (response.statusCode == 200) {
      return MovieDetail.fromJson(response.data);
    }
  } catch (e) {
    print("Detail error: $e");
  }
  return null;
}

//API lấy credits phim (diễn viên,...)
Future<MovieCredits?> getMovieCredits(int movieId) async {
  try {
    final response = await _dio.get(
      "$_baseUrl/movie/$movieId/credits",
      options: Options(
        headers: {
          "Authorization": "Bearer $_token",
          "accept": "application/json",
        },
      ),
    );

    if (response.statusCode == 200) {
      return MovieCredits.fromJson(response.data);
    }
  } catch (e) {
    print("Credits error: $e");
  }
  return null;
}

//API lấy video(trailer) của phim đó
Future<MovieVideoResponse?> getMovieVideos(int movieId) async {
  try {
    final response = await _dio.get(
      "$_baseUrl/movie/$movieId/videos",
      queryParameters: {
        "language": "en-US",
      },
      options: Options(
        headers: {
          "Authorization": "Bearer $_token",
          "accept": "application/json",
        },
      ),
    );

    if (response.statusCode == 200) {
      return MovieVideoResponse.fromJson(response.data);
    }
  } catch (e) {
    print("Video error: $e");
  }
  return null;
}

}

final apiMovie = ApiMovie();

