import 'package:flutter/material.dart';
import '../services/api_movie.dart';
import '../models/movie.dart';
import 'movie_detail.dart';

class SearchPage extends StatefulWidget {
  final String query;

  const SearchPage({super.key, required this.query});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  
  //chứa kết quả tìm kiếm
  List<Result> results = [];
  
  bool loading = true;

  @override
  void initState() {
    super.initState();
    search();
  }

  Future<void> search() async {
    try {
      //gọi api
      final movie = await apiMovie.searchMovies(widget.query);
      setState(() {
        results = movie.results;
      });
    } catch (e) {
      debugPrint("Search error: $e");
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1C1C1C), Colors.black],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              buildAppBar(),
              Expanded(
                child: loading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Colors.redAccent,
                        ),
                      )
                    : results.isEmpty
                        ? const Center(
                            child: Text(
                              "No results found",
                              style: TextStyle(color: Colors.white70),
                            ),
                          )
                        : GridView.builder(
                            padding: const EdgeInsets.all(12),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                              childAspectRatio: 0.65,
                            ),
                            itemCount: results.length,
                            itemBuilder: (_, i) =>
                                buildMovieItem(results[i]),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

 
  // APP BAR
  Widget buildAppBar() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back,
                color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Search: "${widget.query}"',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  // MOVIE ITEM
  Widget buildMovieItem(Result movie) {
    return GestureDetector(
      //click vào phim -> điều hướng sang chi tiết + movieId
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MovieDetailPage(movieId: movie.id),
          ),
        );
      },
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: movie.posterPath != null
                ? Image.network(
                    "https://image.tmdb.org/t/p/w500${movie.posterPath}",
                    height: 185,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  )
                : Container(
                    height: 185,
                    color: Colors.grey.shade800,
                    child: const Icon(
                      Icons.movie,
                      color: Colors.white54,
                      size: 40,
                    ),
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
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
