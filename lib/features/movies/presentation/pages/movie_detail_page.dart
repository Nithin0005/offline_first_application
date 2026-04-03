import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:mybookingmv/core/utils/constants.dart';
import 'package:mybookingmv/injection_container.dart';
import 'package:mybookingmv/features/movies/domain/entities/movie_entity.dart';
import 'package:mybookingmv/features/movies/domain/repositories/movie_repository.dart';

class MovieDetailPage extends StatefulWidget {
  final MovieEntity movie;
  final int userId;
  final bool initialIsBookmarked;

  const MovieDetailPage({
    super.key,
    required this.movie,
    required this.userId,
    this.initialIsBookmarked = false,
  });

  @override
  State<MovieDetailPage> createState() => _MovieDetailPageState();
}

class _MovieDetailPageState extends State<MovieDetailPage> {
  late bool _isBookmarked;
  bool _toggling = false;

  @override
  void initState() {
    super.initState();
    _isBookmarked = widget.initialIsBookmarked;
  }

  Future<void> _toggleBookmark() async {
    if (_toggling) return;
    setState(() => _toggling = true);

    final repo = sl<MovieRepository>();
    final result = await repo.toggleBookmark(widget.movie, widget.userId);

    result.fold(
      (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(failure.message),
            backgroundColor: Colors.redAccent,
          ),
        );
      },
      (_) {
        setState(() {
          _isBookmarked = !_isBookmarked;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(
                  _isBookmarked ? Icons.bookmark_added : Icons.bookmark_remove,
                  color: Colors.white,
                ),
                const SizedBox(width: 8),
                Text(_isBookmarked ? 'Bookmarked!' : 'Bookmark removed'),
              ],
            ),
            backgroundColor: _isBookmarked ? Colors.green : Colors.orange,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      },
    );

    setState(() => _toggling = false);
  }

  @override
  Widget build(BuildContext context) {
    final movie = widget.movie;
    final posterUrl = '${ApiConstants.tmdbImageBaseUrl}${movie.posterPath}';

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 420,
            pinned: true,
            backgroundColor: const Color(0xFF0A0E1A),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _toggling
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.amber,
                          ),
                        )
                      : Icon(
                          _isBookmarked
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          key: ValueKey(_isBookmarked),
                          color: _isBookmarked ? Colors.amber : Colors.white70,
                          size: 28,
                        ),
                ),
                onPressed: _toggleBookmark,
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: posterUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => const ColoredBox(
                      color: Color(0xFF1A2235),
                      child: Center(
                        child: CircularProgressIndicator(color: Colors.amber),
                      ),
                    ),
                    errorWidget: (_, __, ___) => const ColoredBox(
                      color: Color(0xFF1A2235),
                      child: Icon(Icons.movie, color: Colors.white24, size: 80),
                    ),
                  ),
                  // Gradient fade to background
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0xFF0A0E1A)],
                        stops: [0.5, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined,
                          size: 14, color: Colors.amber),
                      const SizedBox(width: 6),
                      Text(
                        movie.releaseDate.isNotEmpty
                            ? movie.releaseDate
                            : 'Unknown release date',
                        style: const TextStyle(
                          color: Colors.amber,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'Overview',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    movie.overview.isNotEmpty
                        ? movie.overview
                        : 'No description available for this movie.',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                      height: 1.65,
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Bookmark action button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _toggleBookmark,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            _isBookmarked ? Colors.amber : const Color(0xFF1E2A3D),
                        foregroundColor:
                            _isBookmarked ? Colors.black : Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: _isBookmarked
                                ? Colors.amber
                                : Colors.white24,
                          ),
                        ),
                      ),
                      icon: Icon(
                        _isBookmarked
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_add_outlined,
                      ),
                      label: Text(
                        _isBookmarked ? 'Bookmarked' : 'Add to Bookmarks',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
