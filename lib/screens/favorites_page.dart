import 'package:flutter/material.dart';
import 'package:flutter_n6/models/movie_detail.dart';
import 'package:flutter_n6/models/movie.dart';
import 'package:flutter_n6/screens/movie_detail.dart';
import 'package:flutter_n6/services/favorite_service.dart';
import 'package:flutter_n6/services/api_movie.dart';
// import 'package:flutter_n6/models/movie_detail.dart';

class FavoritePage extends StatefulWidget {
  const FavoritePage({super.key});

  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  //danh sách phim để hiển thị
  List<Result> favoriteMovies = [];
  //trạng thái load dữ liệu
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }

  // Chuyển MovieDetail sang Result
  Result movieDetailToResult(MovieDetail detail) {
  return Result(
    id: detail.id,
    title: detail.title ?? 'No title',
    adult: false, // default vì MovieDetail không có
    backdropPath: detail.backdropPath,
    genreIds: detail.genres.map((g) => g.id).toList(),
    originalLanguage: '', // default
    originalTitle: '', // default
    overview: detail.overview ?? '',
    popularity: 0,
    posterPath: detail.posterPath,
    releaseDate: detail.releaseDate,
    video: false,
    voteAverage: 0, // default
    voteCount: 0, // default
  );
}


  Future<void> loadFavorites() async {
    
    setState(() => isLoading = true);

    //lấy ID favorite từ SharedPreferences -> favIds = [550, 299536, 603]
    final favIds = await FavoriteService.getFavorites();
    
    //chứa danh sách phim yêu thích: chỉ chứa phim
    List<Result> favMovies = [];
    //duyệt từng id phim đã yêu thích
    for (var id in favIds) {
      try {
        
        final detail = await apiMovie.getMovieDetail(id);
        
        if (detail != null) {
          favMovies.add(movieDetailToResult(detail));
        }
      } catch (e) {
        debugPrint("Error loading favorite $id: $e");
      }
    }

    setState(() {
      favoriteMovies = favMovies;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Favorites"),
        backgroundColor: Colors.black,
      ),
      backgroundColor: Colors.black,
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.redAccent),
            )
          : favoriteMovies.isEmpty
              ? const Center(
                  child: Text(
                    "No favorite movies",
                    style: TextStyle(color: Colors.white70),
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.65,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: favoriteMovies.length,
                  itemBuilder: (_, i) {
                    final movie = favoriteMovies[i];
                    return GestureDetector(
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MovieDetailPage(movieId: movie.id),
                          ),
                        );
                        // Reload favorites nếu user thay đổi
                        loadFavorites();
                      },
                      child: Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.network(
                              movie.posterPath != null
                                  ? "https://image.tmdb.org/t/p/w500${movie.posterPath}"
                                  : "https://via.placeholder.com/185x278.png?text=No+Image",
                              height: 185,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            movie.title,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
