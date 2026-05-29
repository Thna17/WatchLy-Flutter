class MovieDetailsModel {
  MovieDetailsModel({
    required this.id,
    required this.title,
    required this.overview,
    required this.posterPath,
    required this.backdropPath,
    required this.releaseDate,
    required this.voteAverage,
    required this.runtime,
    required this.status,
    required this.tagline,
    required this.homepage,
    required this.budget,
    required this.revenue,
    required this.certification,
    required this.genres,
    required this.productionCompanies,
    required this.productionCountries,
  });

  final int id;
  final String title;
  final String overview;
  final String posterPath;
  final String backdropPath;
  final String releaseDate;
  final double voteAverage;
  final int runtime;
  final String status;
  final String tagline;
  final String homepage;
  final int budget;
  final int revenue;
  final String certification;
  final List<String> genres;
  final List<String> productionCompanies;
  final List<String> productionCountries;

  factory MovieDetailsModel.fromJson(Map<String, dynamic> json) {
    final releaseDates =
        (json['release_dates'] as Map<String, dynamic>?)?['results']
            as List<dynamic>? ??
        const [];

    String certification = '';
    for (final countryEntry in releaseDates) {
      final countryMap = countryEntry as Map<String, dynamic>;
      if (countryMap['iso_3166_1'] != 'US') continue;

      final releases =
          countryMap['release_dates'] as List<dynamic>? ?? const [];
      for (final releaseEntry in releases) {
        final releaseMap = releaseEntry as Map<String, dynamic>;
        final value = (releaseMap['certification'] as String? ?? '').trim();
        if (value.isNotEmpty) {
          certification = value;
          break;
        }
      }

      if (certification.isNotEmpty) break;
    }

    List<String> readNameList(String key) {
      final values = json[key] as List<dynamic>? ?? const [];
      return values
          .map(
            (item) => ((item as Map<String, dynamic>)['name'] as String? ?? '')
                .trim(),
          )
          .where((item) => item.isNotEmpty)
          .toList();
    }

    return MovieDetailsModel(
      id: json['id'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      overview: json['overview'] as String? ?? '',
      posterPath: json['poster_path'] as String? ?? '',
      backdropPath: json['backdrop_path'] as String? ?? '',
      releaseDate: json['release_date'] as String? ?? '',
      voteAverage: (json['vote_average'] ?? 0).toDouble(),
      runtime: json['runtime'] as int? ?? 0,
      status: json['status'] as String? ?? '',
      tagline: json['tagline'] as String? ?? '',
      homepage: json['homepage'] as String? ?? '',
      budget: json['budget'] as int? ?? 0,
      revenue: json['revenue'] as int? ?? 0,
      certification: certification,
      genres: readNameList('genres'),
      productionCompanies: readNameList('production_companies'),
      productionCountries: readNameList('production_countries'),
    );
  }
}
