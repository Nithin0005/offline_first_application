import 'package:equatable/equatable.dart';

class MovieEntity extends Equatable {
  final int id;
  final String title;
  final String overview;
  final String posterPath;
  final String releaseDate;
  final bool isBookmarked;
  final int? userId; // Link bookmark to specific user

  const MovieEntity({
    required this.id,
    required this.title,
    required this.overview,
    required this.posterPath,
    required this.releaseDate,
    this.isBookmarked = false,
    this.userId,
  });

  MovieEntity copyWith({bool? isBookmarked, int? userId}) {
    return MovieEntity(
      id: id,
      title: title,
      overview: overview,
      posterPath: posterPath,
      releaseDate: releaseDate,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      userId: userId ?? this.userId,
    );
  }

  @override
  List<Object?> get props => [id, title, overview, posterPath, releaseDate, isBookmarked, userId];
}
