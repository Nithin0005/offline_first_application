import 'package:hive/hive.dart';
import '../../domain/entities/movie_entity.dart';

part 'movie_model.g.dart';

@HiveType(typeId: 2)
class MovieModel extends MovieEntity {
  @HiveField(0)
  final int id;
  @HiveField(1)
  final String title;
  @HiveField(2)
  final String overview;
  @HiveField(3)
  final String posterPath;
  @HiveField(4)
  final String releaseDate;
  @HiveField(5)
  final bool isBookmarked;
  @HiveField(6)
  final int? userId; 

  const MovieModel({
    required this.id,
    required this.title,
    required this.overview,
    required this.posterPath,
    required this.releaseDate,
    this.isBookmarked = false,
    this.userId,
  }) : super(
          id: id,
          title: title,
          overview: overview,
          posterPath: posterPath,
          releaseDate: releaseDate,
          isBookmarked: isBookmarked,
          userId: userId,
        );

  factory MovieModel.fromJson(Map<String, dynamic> json) {
    return MovieModel(
      id: json['id'],
      title: json['title'] ?? json['name'] ?? '',
      overview: json['overview'] ?? '',
      posterPath: json['poster_path'] ?? '',
      releaseDate: json['release_date'] ?? json['first_air_date'] ?? '',
    );
  }

  factory MovieModel.fromEntity(MovieEntity entity) {
    return MovieModel(
      id: entity.id,
      title: entity.title,
      overview: entity.overview,
      posterPath: entity.posterPath,
      releaseDate: entity.releaseDate,
      isBookmarked: entity.isBookmarked,
      userId: entity.userId,
    );
  }
}
