import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
// import 'package:flutter_n6/Show_User.dart';
// import 'package:flutter_n6/models/movie.dart';
import 'package:flutter_n6/screens/home_page.dart';
import 'package:flutter_n6/services/api_user.dart';
import 'package:flutter_n6/models/user.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  //Quản lý và validate toàn form
  final _formKey = GlobalKey<FormState>();

  //Lấy dữ liệu từ form
  final TextEditingController _userController = TextEditingController();
  final TextEditingController _passController = TextEditingController();

  bool _showPassword = false;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // BACKGROUND IMAGE
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: NetworkImage(
                  "https://image.tmdb.org/t/p/original/8YFL5QQVPy3AgrEQxNYVSgiPEbe.jpg",
                ),
                fit: BoxFit.cover,
              ),
            ),
          ),

          // DARK GRADIENT OVERLAY
Container(
  decoration: BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Colors.black.withValues(alpha: 0.2),  // Lighter black
        Colors.black.withValues(alpha: 0.4),  // Lighter black
        Colors.black.withValues(alpha: 0.7),  // Slightly darker black
      ],
    ),
  ),
),

          // LOGIN CARD
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white12),
                    ),
                    //Validate nhiều field cùng 1 lúc -> gọi _formKey.currentState!.validate()
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // LOGO
                          const Icon(
                            Icons.movie_creation_rounded,
                            color: Colors.redAccent,
                            size: 64,
                          ),
                          const SizedBox(height: 12),

                          const Text(
                            "Movie App",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 30),

                          // USERNAME
                          TextFormField(
                            controller: _userController,
                            style: const TextStyle(color: Colors.white),
                            decoration: _inputDecoration(
                              label: "Username",
                              icon: Icons.person,
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Nhập username";
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 20),

                          // PASSWORD
                          TextFormField(
                            controller: _passController,
                            obscureText: !_showPassword,
                            style: const TextStyle(color: Colors.white),
                            decoration: _inputDecoration(
                              label: "Password",
                              icon: Icons.lock,
                              suffix: IconButton(
                                icon: Icon(
                                  _showPassword
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                  color: Colors.white70,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _showPassword = !_showPassword;
                                  });
                                },
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Nhập mật khẩu";
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 30),

                          // login button
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _login, //khi đang login thì button không thể click tiếp được nữa
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.redAccent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: _isLoading
                                  ? const CircularProgressIndicator(
                                      color: Colors.white,
                                    )
                                  : const Text(
                                      "LOGIN",
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color:CupertinoColors.white,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  //Tránh duplicate -> dung chung style cho phần input
  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white70),
      prefixIcon: Icon(icon, color: Colors.white),
      suffixIcon: suffix,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.white38),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    );
  }

  //login
  Future<void> _login() async {
    //chạy toàn bộ validator của toàn form, sai -> không chạy tiếp
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      //Lấy dữ liệu
      String username = _userController.text.trim();
      String password = _passController.text.trim();

      //gọi api
      String? token = await apiUser.login(username, password);

      if (token == null) {
        _showError("Sai tên đăng nhập hoặc mật khẩu");
        setState(() => _isLoading = false);
        return;
      }

      //Lấy thông tin user
      MyUser? user = await apiUser.getUserInfo(token);

      setState(() => _isLoading = false);

      if (user == null) {
        _showError("Không lấy được thông tin người dùng");
        return;
      }

      //điều hướng sang trang homepage
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
        builder: (context) => const HomePage(),
        ),
      );
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.redAccent,
      ),
    );
  }
}
