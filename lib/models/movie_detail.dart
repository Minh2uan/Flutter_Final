class MovieDetail {
  bool adult;
  String? backdropPath;
  int budget;
  List<Genre> genres;
  int id;
  String overview;
  String? posterPath;
  DateTime? releaseDate;
  int runtime;
  String title;
  double voteAverage;

  MovieDetail({
    required this.adult,
    required this.backdropPath,
    required this.budget,
    required this.genres,
    required this.id,
    required this.overview,
    required this.posterPath,
    required this.releaseDate,
    required this.runtime,
    required this.title,
    required this.voteAverage,
  });

  factory MovieDetail.fromJson(Map<String, dynamic> json) {
    return MovieDetail(
      adult: json["adult"] ?? false,
      backdropPath: json["backdrop_path"],
      budget: json["budget"] ?? 0,
      genres: json["genres"] != null
          ? List<Genre>.from(
              json["genres"].map((x) => Genre.fromJson(x)))
          : [],
      id: json["id"],
      overview: json["overview"] ?? "",
      posterPath: json["poster_path"],
      releaseDate:
          json["release_date"] != null && json["release_date"] != ""
              ? DateTime.tryParse(json["release_date"])
              : null,
      runtime: json["runtime"] ?? 0,
      title: json["title"] ?? "",
      voteAverage: (json["vote_average"] ?? 0).toDouble(),
    );
  }
}

class Genre {
  int id;
  String name;

  Genre({required this.id, required this.name});

  factory Genre.fromJson(Map<String, dynamic> json) {
    return Genre(
      id: json["id"],
      name: json["name"],
    );
  }
}
