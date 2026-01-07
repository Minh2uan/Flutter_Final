import 'package:flutter/material.dart';
import 'package:flutter_n6/screens/favorites_page.dart';
import '../services/api_movie.dart';
import '../models/movie.dart';
import 'movie_detail.dart';
import 'search_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {


  // Dữ liệu phim (API response)
  Movie? popular, topRated, upcoming;

  // Trạng thái loading
  bool isLoading = true;

  // Controller search
  final TextEditingController _searchCtrl = TextEditingController();


  @override
  void initState() {
    super.initState();
    loadMovies(); // chạy 1 lần khi mở HomePage
  }


  // API
  Future<void> loadMovies() async {
    popular = await apiMovie.getPopular();
    topRated = await apiMovie.getTopRated();
    upcoming = await apiMovie.getUpcoming();
    setState(() => isLoading = false);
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
                child: isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Colors.redAccent,
                        ),
                      )
                    : SingleChildScrollView(
                        child: Column(
                          children: [
                            buildSection("| Popular", popular!),
                            buildSection("| Top Rated", topRated!),
                            buildSection("| Upcoming", upcoming!),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: buildBottomNav(),
    );
  }

 
  // APP BAR (SEARCH)
  Widget buildAppBar() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: TextField(
        controller: _searchCtrl,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: "Search movie...",
          hintStyle: const TextStyle(color: Colors.white54),
          prefixIcon: const Icon(Icons.search, color: Colors.white),
          enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.white54),
          ),
        ),
        //click enter -> điều hướng qua search_page
        onSubmitted: (query) {
          if (query.trim().isEmpty) return;

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SearchPage(query: query),
            ),
          );

          _searchCtrl.clear();
        },
      ),
    );
  }

  
  // MOVIE SECTION
  Widget buildSection(String title, Movie movie) {
    
    final ScrollController scrollCtrl = ScrollController();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.arrow_back_ios,
                    color: Colors.redAccent, size: 18),
                //nút mũi tên trái
                onPressed: () {
                  scrollCtrl.animateTo(
                    scrollCtrl.offset - 150,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.ease,
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios,
                    color: Colors.redAccent, size: 18),
                //nút mũi tên phải
                onPressed: () {
                  scrollCtrl.animateTo(
                    scrollCtrl.offset + 150,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.ease,
                  );
                },
              ),
            ],
          ),
        ),
        SizedBox(
          height: 235,
          child: ListView.builder(
            controller: scrollCtrl,
            scrollDirection: Axis.horizontal,//ngang
            itemCount: movie.results.length,
            itemBuilder: (_, i) =>
                movieCard(movie.results[i]),
          ),
        ),
      ],
    );
  }


  // MOVIE CARD
  Widget movieCard(Result item) {
    return GestureDetector(
      //click vào phim điều hướng qua chi tiết + gửi kèm movieid
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                MovieDetailPage(movieId: item.id),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 5),
        width: 145,
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.network(
                "https://image.tmdb.org/t/p/w500${item.posterPath}",
                height: 185,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              item.title,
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
      ),
    );
  }


  // BOTTOM NAV
  Widget buildBottomNav() {
    return BottomNavigationBar(
      backgroundColor: const Color(0xFF121212),
      selectedItemColor: Colors.redAccent,
      unselectedItemColor: Colors.white70,
      //click vào icon yêu thích -> điều hướng qua trang yêu thích
      onTap: (index) {
        if (index == 1) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const FavoritePage(),
            ),
          );
        }
      },
      items: const [
        BottomNavigationBarItem(
            icon: Icon(Icons.home), label: "Home"),
        BottomNavigationBarItem(
            icon: Icon(Icons.favorite), label: "Favorites"),
        BottomNavigationBarItem(
            icon: Icon(Icons.person), label: "Profile"),
      ],
    );
  }
}
