import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/movie_entity.dart';
import '../../domain/repositories/movie_repository.dart';
import '../datasources/movie_local_datasource.dart';
import '../datasources/movie_remote_datasource.dart';
import '../models/movie_model.dart';

class MovieRepositoryImpl implements MovieRepository {
  final MovieRemoteDataSource remote;
  final MovieLocalDataSource local;
  final NetworkInfo networkInfo;

  MovieRepositoryImpl({
    required this.remote,
    required this.local,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<MovieEntity>>> getTrendingMovies(int page) async {
    if (await networkInfo.isConnected) {
      try {
        final remoteMovies = await remote.getTrendingMovies(page);
        return Right(remoteMovies);
      } catch (e) {
        return const Left(ServerFailure());
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, MovieEntity>> getMovieDetails(int movieId) async {
    if (await networkInfo.isConnected) {
      try {
        final movie = await remote.getMovieDetails(movieId);
        return Right(movie);
      } catch (e) {
        return const Left(ServerFailure());
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, void>> toggleBookmark(MovieEntity movie, int userId) async {
    try {
      final bookmarks = await local.getBookmarkedMovies(userId);
      final exists = bookmarks.any((m) => m.id == movie.id);

      if (exists) {
        await local.removeBookmark(movie.id, userId);
      } else {
        await local.bookmarkMovie(MovieModel.fromEntity(movie), userId);
      }
      return const Right(null);
    } catch (e) {
      return const Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, List<MovieEntity>>> getBookmarkedMovies(int userId) async {
    try {
      final bookmarks = await local.getBookmarkedMovies(userId);
      return Right(bookmarks);
    } catch (e) {
      return const Left(CacheFailure());
    }
  }
}
