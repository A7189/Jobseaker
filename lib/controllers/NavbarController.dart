import 'package:flutter/material.dart';

// Class ini akan menjadi "Single Source of Truth" untuk state navigasi.
// Dia menggunakan ChangeNotifier untuk memberitahu widget lain ketika datanya berubah.
class NavController extends ChangeNotifier {
  // _currentIndex adalah state internal yang kita simpan.
  // Diawali dengan 0 (tab Home).
  int _currentIndex = 0;

  // Ini adalah "getter" publik agar widget lain bisa membaca
  // state currentIndex tanpa bisa mengubahnya secara langsung.
  int get currentIndex => _currentIndex;

  // Ini adalah satu-satunya method untuk mengubah tab.
  void changeTab(int index) {
    _currentIndex = index;
    // notifyListeners() adalah method penting dari ChangeNotifier.
    // Ini akan memberitahu semua widget yang "mendengarkan" controller ini
    // untuk membangun ulang dirinya (rebuild).
    notifyListeners();
  }
}
