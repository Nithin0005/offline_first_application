import 'package:dartz/dartz.dart';
import 'package:mybookingmv/core/error/failures.dart';
import 'package:mybookingmv/features/movies/domain/entities/movie_entity.dart';

abstract class MovieRepository {
  Future<Either<Failure, List<MovieEntity>>> getTrendingMovies(int page);
  Future<Either<Failure, MovieEntity>> getMovieDetails(int movieId);
  Future<Either<Failure, void>> toggleBookmark(MovieEntity movie, int userId);
  Future<Either<Failure, List<MovieEntity>>> getBookmarkedMovies(int userId);
}
