import 'package:watchly_app/app/config/api_constants.dart';
import 'package:watchly_app/app/models/movie_model.dart';

class MovieItem {
  const MovieItem({
    required this.id,
    required this.title,
    required this.genreLabel,
    required this.rating,
    required this.imageUrl,
  });

  final int id;
  final String title;
  final String genreLabel;
  final double rating;
  final String imageUrl;

  factory MovieItem.fromTmdb(MovieModel movie) {
    final year = movie.releaseDate.length >= 4
        ? movie.releaseDate.substring(0, 4)
        : 'N/A';

    final imageUrl = movie.posterPath.isEmpty
        ? ''
        : '${ApiConstants.tmdbImageBaseUrl}${movie.posterPath}';

    return MovieItem(
      id: movie.id,
      title: movie.title,
      genreLabel: year,
      rating: movie.voteAverage,
      imageUrl: imageUrl,
    );
  }
}
