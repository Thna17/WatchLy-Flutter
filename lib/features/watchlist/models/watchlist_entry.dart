import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:watchly_app/app/config/api_constants.dart';
import 'package:watchly_app/app/models/movie_details_model.dart';

class WatchlistEntry {
  const WatchlistEntry({
    required this.movieId,
    required this.title,
    required this.genreLabel,
    required this.tmdbRating,
    required this.imageUrl,
    required this.note,
    required this.isFavorite,
    required this.isWatched,
    this.userRating,
    this.createdAt,
    this.updatedAt,
  });

  final int movieId;
  final String title;
  final String genreLabel;
  final double tmdbRating;
  final String imageUrl;
  final String note;
  final bool isFavorite;
  final bool isWatched;
  final double? userRating;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get hasNote => note.trim().isNotEmpty;
  bool get hasUserRating => userRating != null && userRating! > 0;

  factory WatchlistEntry.fromMovieDetails(MovieDetailsModel movie) {
    final releaseYear = movie.releaseDate.length >= 4
        ? movie.releaseDate.substring(0, 4)
        : 'Movie';
    final primaryGenre = movie.genres.isNotEmpty
        ? movie.genres.first
        : releaseYear;
    final posterPath = movie.posterPath.isNotEmpty
        ? movie.posterPath
        : movie.backdropPath;

    return WatchlistEntry(
      movieId: movie.id,
      title: movie.title,
      genreLabel: primaryGenre,
      tmdbRating: movie.voteAverage,
      imageUrl: posterPath.isEmpty
          ? ''
          : '${ApiConstants.tmdbImageBaseUrl}$posterPath',
      note: '',
      isFavorite: false,
      isWatched: false,
    );
  }

  factory WatchlistEntry.fromFirestore(Map<String, dynamic> json) {
    return WatchlistEntry(
      movieId: json['movieId'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      genreLabel: json['genreLabel'] as String? ?? 'Movie',
      tmdbRating: (json['tmdbRating'] ?? json['rating'] ?? 0).toDouble(),
      imageUrl: json['imageUrl'] as String? ?? '',
      note: json['note'] as String? ?? '',
      isFavorite: json['isFavorite'] as bool? ?? false,
      isWatched: json['isWatched'] as bool? ?? false,
      userRating: (json['userRating'] as num?)?.toDouble(),
      createdAt: _readTimestamp(json['createdAt']),
      updatedAt: _readTimestamp(json['updatedAt']),
    );
  }

  WatchlistEntry copyWith({
    int? movieId,
    String? title,
    String? genreLabel,
    double? tmdbRating,
    String? imageUrl,
    String? note,
    bool? isFavorite,
    bool? isWatched,
    double? userRating,
    bool userRatingChanged = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return WatchlistEntry(
      movieId: movieId ?? this.movieId,
      title: title ?? this.title,
      genreLabel: genreLabel ?? this.genreLabel,
      tmdbRating: tmdbRating ?? this.tmdbRating,
      imageUrl: imageUrl ?? this.imageUrl,
      note: note ?? this.note,
      isFavorite: isFavorite ?? this.isFavorite,
      isWatched: isWatched ?? this.isWatched,
      userRating: userRatingChanged ? userRating : this.userRating,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'movieId': movieId,
      'title': title,
      'genreLabel': genreLabel,
      'tmdbRating': tmdbRating,
      'imageUrl': imageUrl,
      'note': note.trim(),
      'isFavorite': isFavorite,
      'isWatched': isWatched,
      'userRating': userRating,
    };
  }

  static DateTime? _readTimestamp(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }
}
