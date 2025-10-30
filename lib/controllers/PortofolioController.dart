import 'dart:io'; // Untuk File
import 'package:flutter/material.dart';
import 'package:ukk_jobsueeker/models/Profile/PortofolioModels.dart';
import 'package:ukk_jobsueeker/services/Profile/PortofolioService.dart';


class PortfolioController with ChangeNotifier {
  final PortfolioService _portfolioService = PortfolioService();

  List<PortfolioModel> _items = [];
  List<PortfolioModel> get items => _items;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  PortfolioController() {
    // Ambil data portofolio saat controller dibuat
    fetchPortfolio();
  }

  // Fungsi untuk mengambil data dari service
  Future<void> fetchPortfolio() async {
    _isLoading = true;
    _errorMessage = '';
    // Hindari notify jika sudah ada data, agar tidak flicker saat refresh
    if (_items.isEmpty) {
       notifyListeners();
    }


    try {
      _items = await _portfolioService.getPortfolio();
    } catch (e) {
      _errorMessage = e.toString();
      print("PortfolioController Error: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fungsi untuk menambah item baru (skill, deskripsi, dan file)
  Future<bool> addPortfolioItem(String skill, String description, String? filePath) async {
     _isLoading = true;
     _errorMessage = '';
     notifyListeners();
     bool isSuccess = false;

     try {
       // 1. Buat entri portofolio (skill & deskripsi)
       // Dapatkan ID item baru dari backend
       String? newId = await _portfolioService.createPortfolio(skill, description);

       if (newId != null) {
          // 2. Jika ID didapat DAN ada file, upload filenya
          if (filePath != null && filePath.isNotEmpty) {
             print("Uploading file for new portfolio ID: $newId");
             bool uploadSuccess = await _portfolioService.uploadPortfolioFile(newId, filePath);
             if (!uploadSuccess) {
                // Jika upload file gagal, beri tahu user
                _errorMessage = "Gagal mengupload file, tapi data teks tersimpan.";
                // Tetap anggap sukses agar list di-refresh
             }
          }
          isSuccess = true;
       } else {
          _errorMessage = "Gagal membuat entri portofolio (ID tidak didapat).";
       }

     } catch (e) {
        _errorMessage = e.toString();
        isSuccess = false;
     } finally {
       _isLoading = false; // Berhenti loading
       // Selalu refresh list setelah menambah (baik sukses/gagal upload file)
       if (isSuccess) {
          await fetchPortfolio(); // Refresh data dari server
       }
       notifyListeners(); // Update UI
     }
     return isSuccess;
  }

   // Fungsi untuk menghapus item
  Future<void> deletePortfolioItem(String portfolioId) async {
     _isLoading = true; // Bisa juga pakai state loading per-item nanti
     _errorMessage = '';
     notifyListeners();

     try {
        bool success = await _portfolioService.deletePortfolio(portfolioId);
        if (success) {
           // Hapus dari list lokal agar UI update instan
           _items.removeWhere((item) => item.id == portfolioId);
           print("Item $portfolioId deleted.");
        } else {
           _errorMessage = "Gagal menghapus item.";
        }
     } catch (e) {
        _errorMessage = e.toString();
     } finally {
        _isLoading = false;
        notifyListeners();
     }
  }

}
