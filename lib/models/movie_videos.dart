class MovieVideoResponse {
  final List<MovieVideo> results;

  MovieVideoResponse({required this.results});

  factory MovieVideoResponse.fromJson(Map<String, dynamic> json) {
    return MovieVideoResponse(
      results: (json['results'] as List)
          .map((e) => MovieVideo.fromJson(e))
          .toList(),
    );
  }
}

class MovieVideo {
  final String id;
  final String key;
  final String name;
  final String site;
  final String type;

  MovieVideo({
    required this.id,
    required this.key,
    required this.name,
    required this.site,
    required this.type,
  });

  factory MovieVideo.fromJson(Map<String, dynamic> json) {
    return MovieVideo(
      id: json['id'],
      key: json['key'],
      name: json['name'],
      site: json['site'],
      type: json['type'],
    );
  }
}
