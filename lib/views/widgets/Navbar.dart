import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ukk_jobsueeker/controllers/NavbarController.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;

  const CustomBottomNavBar({
    Key? key,
    required this.currentIndex,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Mengambil instance NavController dari 'provider' tanpa mendengarkan perubahan,
    // karena kita hanya butuh memanggil method-nya.
    final navController = Provider.of<NavController>(context, listen: false);

    return Container(
      // Dekorasi untuk membuat bentuk dan bayangan
      decoration: BoxDecoration(
        color: Colors.white,
        // Hanya sudut atas yang melengkung, persis seperti desain
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, -3), // Bayangan mengarah ke atas
          ),
        ],
      ),
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.transparent, // Biar warna Container yang terlihat
        elevation: 0,
        selectedItemColor: const Color(0xFF0059FF), // Warna hijau untuk ikon aktif
        unselectedItemColor: Colors.grey[400], // Warna abu-abu untuk ikon non-aktif
        currentIndex: currentIndex,
        showUnselectedLabels: false, // Sembunyikan label
        showSelectedLabels: false,
        onTap: (index) {
          // Saat item ditekan, kita panggil method di controller
          // untuk mengubah state.
          navController.changeTab(index);
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined), // Ikon saat non-aktif
            activeIcon: Icon(Icons.home),      // Ikon saat aktif (filled)
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark_border_outlined),
            activeIcon: Icon(Icons.bookmark),
            label: 'Saved',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

