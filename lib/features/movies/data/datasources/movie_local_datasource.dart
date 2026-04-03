import 'package:hive/hive.dart';
import '../models/movie_model.dart';

abstract class MovieLocalDataSource {
  Future<void> bookmarkMovie(MovieModel movie, int userId);
  Future<void> removeBookmark(int movieId, int userId);
  Future<List<MovieModel>> getBookmarkedMovies(int userId);
}

class MovieLocalDataSourceImpl implements MovieLocalDataSource {
  final Box<MovieModel> bookmarkBox;

  MovieLocalDataSourceImpl(this.bookmarkBox);

  String _getKey(int movieId, int userId) => '${movieId}_$userId';

  @override
  Future<void> bookmarkMovie(MovieModel movie, int userId) async {
    final bookmarkedMovie = MovieModel(
      id: movie.id,
      title: movie.title,
      overview: movie.overview,
      posterPath: movie.posterPath,
      releaseDate: movie.releaseDate,
      isBookmarked: true,
      userId: userId,
    );
    await bookmarkBox.put(_getKey(movie.id, userId), bookmarkedMovie);
  }

  @override
  Future<void> removeBookmark(int movieId, int userId) async {
    await bookmarkBox.delete(_getKey(movieId, userId));
  }

  @override
  Future<List<MovieModel>> getBookmarkedMovies(int userId) async {
    return bookmarkBox.values.where((movie) => movie.userId == userId).toList();
  }
}
