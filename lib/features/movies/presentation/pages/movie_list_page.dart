import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mybookingmv/core/utils/constants.dart';
import 'package:mybookingmv/injection_container.dart';
import 'package:mybookingmv/features/movies/domain/repositories/movie_repository.dart';
import 'package:mybookingmv/features/movies/presentation/bloc/movie_bloc.dart';
import 'package:mybookingmv/features/movies/presentation/pages/movie_detail_page.dart';

class MovieListPage extends StatelessWidget {
  final int userId;

  const MovieListPage({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MovieBloc(repository: sl<MovieRepository>())
        ..add(FetchTrendingMoviesEvent(userId: userId)),
      child: Scaffold(
        backgroundColor: const Color(0xFF0A0E1A),
        appBar: _buildAppBar(context),
        body: MovieListBody(userId: userId),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFF0A0E1A),
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Trending Movies',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'Powered by TMDB',
            style: TextStyle(color: Colors.white54, fontSize: 11),
          ),
        ],
      ),
      actions: [
        Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.bookmark_rounded, color: Colors.amber),
            tooltip: 'My Bookmarks',
            onPressed: () => _showBookmarks(ctx),
          ),
        ),
      ],
    );
  }

  void _showBookmarks(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) {
        return BlocProvider.value(
          value: context.read<MovieBloc>(),
          child: DraggableScrollableSheet(
            initialChildSize: 0.85,
            maxChildSize: 0.95,
            minChildSize: 0.5,
            expand: false,
            builder: (ctx, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF12192B),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'My Bookmarks',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Expanded(
                      child: BlocBuilder<MovieBloc, MovieState>(
                        builder: (context, state) {
                          if (state is MovieLoaded) {
                            final bookmarks = state.bookmarks;
                            if (bookmarks.isEmpty) {
                              return const Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.bookmark_border, size: 64, color: Colors.white24),
                                    SizedBox(height: 16),
                                    Text('No bookmarks yet', style: TextStyle(color: Colors.white54)),
                                  ],
                                ),
                              );
                            }
                            return ListView.builder(
                              controller: scrollController,
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: bookmarks.length,
                              itemBuilder: (context, index) {
                                final movie = bookmarks[index];
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1E2A3D),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.all(8),
                                    leading: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: CachedNetworkImage(
                                        imageUrl: '${ApiConstants.tmdbImageBaseUrl}${movie.posterPath}',
                                        width: 50,
                                        height: 70,
                                        fit: BoxFit.cover,
                                        placeholder: (_, __) => Container(
                                          width: 50,
                                          height: 70,
                                          color: Colors.white12,
                                          child: const Icon(Icons.movie, color: Colors.white24),
                                        ),
                                        errorWidget: (_, __, ___) => const Icon(Icons.broken_image, color: Colors.white24),
                                      ),
                                    ),
                                    title: Text(
                                      movie.title,
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    subtitle: Text(
                                      movie.releaseDate,
                                      style: const TextStyle(color: Colors.white54, fontSize: 12),
                                    ),
                                    trailing: const Icon(Icons.bookmark_rounded, color: Colors.amber, size: 20),
                                  ),
                                );
                              },
                            );
                          }
                          return const Center(child: CircularProgressIndicator());
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class MovieListBody extends StatefulWidget {
  final int userId;

  const MovieListBody({super.key, required this.userId});

  @override
  State<MovieListBody> createState() => _MovieListBodyState();
}

class _MovieListBodyState extends State<MovieListBody> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.85) {
      context.read<MovieBloc>().add(LoadMoreMoviesEvent(widget.userId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MovieBloc, MovieState>(
      builder: (context, state) {
        if (state is MovieLoading) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.amber),
          );
        }

        if (state is MovieError) {
          return _buildError(context, state.message);
        }

        if (state is MovieLoaded) {
          if (state.movies.isEmpty) {
            return _buildEmpty();
          }
          return _buildMovieGrid(context, state);
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildError(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 72, color: Colors.white24),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white54, fontSize: 15),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry', style: TextStyle(fontWeight: FontWeight.bold)),
              onPressed: () => context.read<MovieBloc>().add(
                FetchTrendingMoviesEvent(userId: widget.userId, isRefresh: true),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.movie_filter, size: 72, color: Colors.white24),
          SizedBox(height: 16),
          Text('No movies found', style: TextStyle(color: Colors.white54, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildMovieGrid(BuildContext context, MovieLoaded state) {
    return RefreshIndicator(
      color: Colors.amber,
      backgroundColor: const Color(0xFF1E2A3D),
      onRefresh: () async {
        context.read<MovieBloc>().add(
          FetchTrendingMoviesEvent(userId: widget.userId, isRefresh: true),
        );
      },
      child: GridView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.58,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: state.movies.length + (state.hasReachedMax ? 0 : 2),
        itemBuilder: (context, index) {
          if (index >= state.movies.length) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.amber),
            );
          }

          final movie = state.movies[index];
          final isBookmarked = state.bookmarks.any((b) => b.id == movie.id);

          return _MovieCard(
            movie: movie,
            isBookmarked: isBookmarked,
            userId: widget.userId,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MovieDetailPage(
                    movie: movie,
                    userId: widget.userId,
                    initialIsBookmarked: isBookmarked,
                  ),
                ),
              ).then((_) {
                context.read<MovieBloc>().add(LoadBookmarksEvent(widget.userId));
              });
            },
          );
        },
      ),
    );
  }
}

class _MovieCard extends StatelessWidget {
  final dynamic movie;
  final bool isBookmarked;
  final int userId;
  final VoidCallback onTap;

  const _MovieCard({
    required this.movie,
    required this.isBookmarked,
    required this.userId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1A2235),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CachedNetworkImage(
                      imageUrl: '${ApiConstants.tmdbImageBaseUrl}${movie.posterPath}',
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        color: const Color(0xFF1E2A3D),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: Colors.amber,
                            strokeWidth: 2,
                          ),
                        ),
                      ),
                      errorWidget: (_, __, ___) => Container(
                        color: const Color(0xFF1E2A3D),
                        child: const Icon(Icons.broken_image, color: Colors.white24, size: 40),
                      ),
                    ),
                    // Gradient overlay
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      height: 60,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [Colors.black.withOpacity(0.7), Colors.transparent],
                          ),
                        ),
                      ),
                    ),
                    // Bookmark badge
                    if (isBookmarked)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.amber,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(Icons.bookmark_rounded, color: Colors.black, size: 14),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 11, color: Colors.white38),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          movie.releaseDate.isNotEmpty ? movie.releaseDate : 'Unknown',
                          style: const TextStyle(color: Colors.white38, fontSize: 11),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
