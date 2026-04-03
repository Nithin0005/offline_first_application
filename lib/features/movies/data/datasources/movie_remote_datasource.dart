import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/constants.dart';
import '../models/movie_model.dart';

abstract class MovieRemoteDataSource {
  Future<List<MovieModel>> getTrendingMovies(int page);
  Future<MovieModel> getMovieDetails(int movieId);
}

class MovieRemoteDataSourceImpl implements MovieRemoteDataSource {
  final Dio dio;

  MovieRemoteDataSourceImpl(this.dio);

  @override
  Future<List<MovieModel>> getTrendingMovies(int page) async {
    try {
      final response = await dio.get(
        "https://api.themoviedb.org/3/trending/movie/day",
        queryParameters: {
          "api_key": "616f871350758895e1437d428e419883",
          "language": "en-US",
        },
        options: Options(
          headers: {
            "Accept": "application/json",
            "User-Agent": "Mozilla/5.0", // 🔥 important
          },
        ),
      );

      print(response.data);

      if (response.statusCode == 200) {
        final List results = response.data['results'] ?? [];
        return results.map((json) => MovieModel.fromJson(json)).toList();
      } else {
        throw ServerException('Status: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<MovieModel> getMovieDetails(int movieId) async {
    try {
      final response = await dio.get(
        '${ApiConstants.tmdbBaseUrl}/movie/$movieId',
        queryParameters: {
          'api_key': ApiConstants.tmdbApiKey,
          'language': 'en-US',
        },
      );

      if (response.statusCode == 200) {
        return MovieModel.fromJson(response.data);
      } else {
        throw ServerException('Status: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }
}
