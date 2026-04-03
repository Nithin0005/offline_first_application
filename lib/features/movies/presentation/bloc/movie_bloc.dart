import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mybookingmv/core/error/failures.dart';
import '../../domain/entities/movie_entity.dart';
import '../../domain/repositories/movie_repository.dart';

// ─── Events ───────────────────────────────────────────────────────────────────

abstract class MovieEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class FetchTrendingMoviesEvent extends MovieEvent {
  final bool isRefresh;
  final int userId;
  FetchTrendingMoviesEvent({this.isRefresh = false, required this.userId});

  @override
  List<Object?> get props => [isRefresh, userId];
}

class LoadMoreMoviesEvent extends MovieEvent {
  final int userId;
  LoadMoreMoviesEvent(this.userId);
}

class ToggleBookmarkEvent extends MovieEvent {
  final MovieEntity movie;
  final int userId;
  ToggleBookmarkEvent(this.movie, this.userId);
}

class LoadBookmarksEvent extends MovieEvent {
  final int userId;
  LoadBookmarksEvent(this.userId);
}

// ─── States ───────────────────────────────────────────────────────────────────

abstract class MovieState extends Equatable {
  @override
  List<Object?> get props => [];
}

class MovieInitial extends MovieState {}

class MovieLoading extends MovieState {}

class MovieLoaded extends MovieState {
  final List<MovieEntity> movies;
  final List<MovieEntity> bookmarks;
  final bool hasReachedMax;

  MovieLoaded({
    required this.movies,
    required this.bookmarks,
    required this.hasReachedMax,
  });

  @override
  List<Object?> get props => [movies, bookmarks, hasReachedMax];
}

class MovieError extends MovieState {
  final String message;
  MovieError(this.message);

  @override
  List<Object?> get props => [message];
}

// ─── BLoC ─────────────────────────────────────────────────────────────────────

class MovieBloc extends Bloc<MovieEvent, MovieState> {
  final MovieRepository repository;
  int currentPage = 1;

  MovieBloc({required this.repository}) : super(MovieInitial()) {
    on<FetchTrendingMoviesEvent>(_onFetchTrending);
    on<LoadMoreMoviesEvent>(_onLoadMore);
    on<ToggleBookmarkEvent>(_onToggleBookmark);
    on<LoadBookmarksEvent>(_onLoadBookmarks);
  }

  Future<void> _onFetchTrending(
    FetchTrendingMoviesEvent event,
    Emitter<MovieState> emit,
  ) async {
    if (event.isRefresh) currentPage = 1;
    emit(MovieLoading());

    // Load bookmarks for this user
    final bookmarkRes = await repository.getBookmarkedMovies(event.userId);
    final bookmarks = bookmarkRes.getOrElse(() => []);

    // Fetch trending movies
    final result = await repository.getTrendingMovies(currentPage);
    result.fold(
      (failure) => emit(MovieError(failure.message)),
      (movies) {
        currentPage++;
        emit(MovieLoaded(
          movies: movies,
          bookmarks: bookmarks,
          hasReachedMax: movies.isEmpty,
        ));
      },
    );
  }

  Future<void> _onLoadMore(
    LoadMoreMoviesEvent event,
    Emitter<MovieState> emit,
  ) async {
    if (state is! MovieLoaded) return;
    final currentState = state as MovieLoaded;
    if (currentState.hasReachedMax) return;

    final result = await repository.getTrendingMovies(currentPage);
    result.fold(
      (failure) => emit(MovieError(failure.message)),
      (movies) {
        if (movies.isEmpty) {
          emit(MovieLoaded(
            movies: currentState.movies,
            bookmarks: currentState.bookmarks,
            hasReachedMax: true,
          ));
        } else {
          currentPage++;
          emit(MovieLoaded(
            movies: currentState.movies + movies,
            bookmarks: currentState.bookmarks,
            hasReachedMax: false,
          ));
        }
      },
    );
  }

  Future<void> _onToggleBookmark(
    ToggleBookmarkEvent event,
    Emitter<MovieState> emit,
  ) async {
    await repository.toggleBookmark(event.movie, event.userId);

    final bookmarkRes = await repository.getBookmarkedMovies(event.userId);
    final bookmarks = bookmarkRes.getOrElse(() => []);

    if (state is MovieLoaded) {
      final currentState = state as MovieLoaded;
      emit(MovieLoaded(
        movies: currentState.movies,
        bookmarks: bookmarks,
        hasReachedMax: currentState.hasReachedMax,
      ));
    }
  }

  Future<void> _onLoadBookmarks(
    LoadBookmarksEvent event,
    Emitter<MovieState> emit,
  ) async {
    final result = await repository.getBookmarkedMovies(event.userId);
    result.fold(
      (failure) => null, // silently fail bookmark load
      (bookmarks) {
        if (state is MovieLoaded) {
          final currentState = state as MovieLoaded;
          emit(MovieLoaded(
            movies: currentState.movies,
            bookmarks: bookmarks,
            hasReachedMax: currentState.hasReachedMax,
          ));
        }
      },
    );
  }
}
