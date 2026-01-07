import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/movie_detail.dart';
import '../models/movie_credits.dart';
import '../models/movie_videos.dart';
import '../services/api_movie.dart';
import '../services/favorite_service.dart'; 

class MovieDetailPage extends StatefulWidget {
  
  //movieId gửi kèm
  final int movieId;

  const MovieDetailPage({super.key, required this.movieId});

  @override
  State<MovieDetailPage> createState() => _MovieDetailPageState();
}

//Dữ liệu trang chi tiết
class _MovieDetailPageState extends State<MovieDetailPage> {
  
  MovieDetail? detail;
  MovieCredits? credits;
  MovieVideoResponse? videos;
  bool isLoading = true;

  // trạng thái yêu thích:đỏ hoặc trắng
  bool isFavorite = false;

  @override
  void initState() {
    super.initState();
    loadDetail();
    checkFavorite(); // kiểm tra favorite
  }

  //LOAD DETAIL:thông tin phim, cast, trailer
  Future<void> loadDetail() async {
    //gọi api
    try {
      detail = await apiMovie.getMovieDetail(widget.movieId);
      credits = await apiMovie.getMovieCredits(widget.movieId);
      videos = await apiMovie.getMovieVideos(widget.movieId);
    } catch (e) {
      debugPrint("Detail error: $e");
    }
    setState(() => isLoading = false);
  }

  //CHECK FAVORITE 
  Future<void> checkFavorite() async {
    final fav = await FavoriteService.isFavorite(widget.movieId);
    setState(() => isFavorite = fav); //nếu true --> đỏ, false trắng
  }

  //TOGGLE FAVORITE:thêm or xóa
  Future<void> toggleFavorite() async {
    
    await FavoriteService.toggleFavorite(widget.movieId);
    
    //đọc lại trạng thái mới
    final fav = await FavoriteService.isFavorite(widget.movieId);
    setState(() => isFavorite = fav);//nếu true --> đỏ, false trắng
  }

  //OPEN YOUTUBE
  Future<void> openYoutube(String key) async {
    final uri = Uri.parse("https://www.youtube.com/watch?v=$key");
    //mở app youtube (trình duyệt bên ngoài)
    if (!await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    )) {
      debugPrint("Could not launch $uri");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.redAccent),
            )
          : detail == null
              ? const Center(
                  child: Text("Failed to load movie",
                      style: TextStyle(color: Colors.white)),
                )
              : Stack(
                  children: [
                    buildBackdrop(),
                    buildContent(),
                    buildBackButton(),
                  ],
                ),
    );
  }

  //BACKDROP
  Widget buildBackdrop() {
    return SizedBox(
      height: 300,
      width: double.infinity,
      child: detail!.backdropPath == null
          ? Container(
              color: Colors.black,
              child: const Icon(Icons.movie, color: Colors.white54, size: 80),
            )
          : Image.network(
              "https://image.tmdb.org/t/p/w780${detail!.backdropPath}",
              fit: BoxFit.cover,
            ),
    );
  }

  //CONTENT 
  Widget buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 250),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tên phim + nút yêu thích
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    detail!.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  //vẽ icon yêu thích
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? Colors.redAccent : Colors.white70,
                  ),
                  onPressed: toggleFavorite,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 18),
                  const SizedBox(width: 4),
                  Text(detail!.voteAverage.toString(),
                      style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text("Overview",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              detail!.overview.isNotEmpty
                  ? detail!.overview
                  : "No overview available.",
              style: const TextStyle(color: Colors.white70, height: 1.5),
            ),
            const SizedBox(height: 20),
            buildInfoRow(
              "Release Date",
              detail!.releaseDate != null
                  ? DateFormat('dd/MM/yyyy').format(detail!.releaseDate!)
                  : "Unknown",
            ),
            buildInfoRow(
              "Runtime",
              detail!.runtime > 0 ? "${detail!.runtime} min" : "Unknown",
            ),
            const SizedBox(height: 10),
            buildGenres(),
            const SizedBox(height: 24),
            buildCastSection(),
            const SizedBox(height: 24),
            buildVideoSection(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget buildInfoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text("$title: ",
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
          Expanded(
            child: Text(value, style: const TextStyle(color: Colors.white70)),
          ),
        ],
      ),
    );
  }

  // GENRES 
  Widget buildGenres() {
    if (detail!.genres.isEmpty) return const SizedBox();
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: detail!.genres
          .map(
            (g) => Chip(
              label: Text(g.name,
                  style: const TextStyle(color: Colors.redAccent)),
              backgroundColor: Colors.redAccent.withOpacity(0.15),
              shape: StadiumBorder(side: BorderSide(color: Colors.redAccent)),
            ),
          )
          .toList(),
    );
  }

  //CAST 
  Widget buildCastSection() {
    if (credits == null || credits!.cast.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Cast",
            style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        SizedBox(
          height: 160,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: credits!.cast.length.clamp(0, 12),
            itemBuilder: (_, i) => buildCastItem(credits!.cast[i]),
          ),
        ),
      ],
    );
  }

  Widget buildCastItem(Cast cast) {
    return Container(
      width: 100,
      margin: const EdgeInsets.only(right: 12),
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundImage: cast.profilePath != null
                ? NetworkImage("https://image.tmdb.org/t/p/w185${cast.profilePath}")
                : null,
            backgroundColor: Colors.grey.shade800,
          ),
          const SizedBox(height: 6),
          Text(cast.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white)),
          Text(cast.character,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }

  // VIDEO
  //vùng hiển thị trailer
  Widget buildVideoSection() {
    //nếu không có videos thì k vẽ
    if (videos == null || videos!.results.isEmpty) {
      return const SizedBox();
    }

    //Lọc dữ liệu lấy từ api về: chỉ lấy trailer, (v) là 1 phần tử trong
    List<MovieVideo> trailers = [];

    for (var v in videos!.results) {
      if (v.site == "YouTube" && v.type == "Trailer") {
      trailers.add(v);
    }
  }

    if (trailers.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Trailer",
            style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        SizedBox(
          height: 170,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: trailers.length,
            itemBuilder: (_, i) => buildTrailerItem(trailers[i]),
          ),
        ),
      ],
    );
  }


  Widget buildTrailerItem(MovieVideo video) {
    return GestureDetector(
      //click vào trailer -> gọi func openYoutube + video.key
      onTap: () => openYoutube(video.key),
      child: Container(
        width: 220,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    "https://img.youtube.com/vi/${video.key}/mqdefault.jpg", //thumbnail
                    height: 120,
                    width: 220,
                    fit: BoxFit.cover,
                  ),
                ),
                Container(
                  height: 50,
                  width: 50,
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.play_arrow,
                      color: Colors.white, size: 32),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(video.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  //BACK BUTTON
  Widget buildBackButton() {
    return SafeArea(
      child: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
    );
  }
}
