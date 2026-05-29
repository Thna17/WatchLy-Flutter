class MovieTrailerModel {
  const MovieTrailerModel({
    required this.id,
    required this.name,
    required this.key,
    required this.site,
    required this.type,
    required this.official,
  });

  final String id;
  final String name;
  final String key;
  final String site;
  final String type;
  final bool official;

  String get youtubeUrl => 'https://www.youtube.com/watch?v=$key';

  factory MovieTrailerModel.fromJson(Map<String, dynamic> json) {
    return MovieTrailerModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      key: json['key'] as String? ?? '',
      site: json['site'] as String? ?? '',
      type: json['type'] as String? ?? '',
      official: json['official'] as bool? ?? false,
    );
  }
}
