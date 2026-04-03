import 'package:dartz/dartz.dart';
import 'package:mybookingmv/core/error/failures.dart';
import '../entities/movie_entity.dart';
import '../repositories/movie_repository.dart';

class GetTrendingMoviesUseCase {
  final MovieRepository repository;

  GetTrendingMoviesUseCase(this.repository);

  Future<Either<Failure, List<MovieEntity>>> execute(int page) async {
    return await repository.getTrendingMovies(page);
  }
}

class ToggleBookmarkUseCase {
  final MovieRepository repository;

  ToggleBookmarkUseCase(this.repository);

  Future<Either<Failure, void>> execute(MovieEntity movie, int userId) async {
    return await repository.toggleBookmark(movie, userId);
  }
}

class GetBookmarksUseCase {
  final MovieRepository repository;

  GetBookmarksUseCase(this.repository);

  Future<Either<Failure, List<MovieEntity>>> execute(int userId) async {
    return await repository.getBookmarkedMovies(userId);
  }
}
