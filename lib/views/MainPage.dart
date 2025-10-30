import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ukk_jobsueeker/controllers/NavbarController.dart';
import 'package:ukk_jobsueeker/views/Society/Home/HomePage.dart';
import 'package:ukk_jobsueeker/views/Society/Profile/ProfilePage.dart';
import 'package:ukk_jobsueeker/views/Society/Saved/SavedPage.dart';
import 'package:ukk_jobsueeker/views/Society/Search/SearchPage.dart';
import 'package:ukk_jobsueeker/views/widgets/Navbar.dart';

class MainPage extends StatelessWidget {
  const MainPage({Key? key}) : super(key: key);

  // Daftar halaman/view untuk setiap tab
  final List<Widget> _pages = const [
    HomePage(), // index 0
    SearchPage(),    // index 1
    SavedPage(),     // index 2
    ProfilePage(),   // index 3
  ];

  @override
  Widget build(BuildContext context) {
    // 'Consumer' adalah widget dari 'provider' yang akan mendengarkan
    // perubahan pada NavController dan membangun ulang UI di bawahnya.
    return Consumer<NavController>(
      builder: (context, navController, child) {
        return Scaffold(
          // Body akan berganti secara dinamis berdasarkan
          // state 'currentIndex' dari controller.
          body: _pages[navController.currentIndex],
          bottomNavigationBar: CustomBottomNavBar(
            currentIndex: navController.currentIndex,
          ),
        );
      },
    );
  }
}

