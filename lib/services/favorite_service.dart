import 'package:shared_preferences/shared_preferences.dart';

//shared_preferences:lưu trữ key-value, nằm trên máy người dùng (local)
//key: "favorite_movies"
//value: ["550", "299536", "603"] -> list[string] --> convert

class FavoriteService {

  //key lưu data
  static const _key = 'favorite_movies';

  // Lấy danh sách favorite
  static Future<List<int>> getFavorites() async {
    //mở SharedPreferences để đọc dữ liệu
    final prefs = await SharedPreferences.getInstance();
    //lấy danh sách phim yêu thích theo key
    final list = prefs.getStringList(_key) ?? [];
    //list<string>->list<int>
    return list.map((e) => int.parse(e)).toList();
  }

  // Kiểm tra một movie có phải favorite không: trả về true false
  static Future<bool> isFavorite(int movieId) async {
    final favs = await getFavorites();
    return favs.contains(movieId);
  }

  // Thêm hoặc xóa favorite
  static Future<void> toggleFavorite(int movieId) async {
    // ghi lại vào SharedPreferences nên mở 1 cái mới
    final prefs = await SharedPreferences.getInstance();
    //lấy danh sách yêu thích hiện tại
    final favs = await getFavorites();

    if (favs.contains(movieId)) {
      favs.remove(movieId);
    } else {
      favs.add(movieId);
    }

    //lưu danh sách mới
    prefs.setStringList(_key, favs.map((e) => e.toString()).toList());
  }
}
