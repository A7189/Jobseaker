import 'package:flutter/material.dart';
import 'package:ukk_jobsueeker/models/Job/JobModels.dart';
import 'package:ukk_jobsueeker/services/Job/JobServices.dart';

class HomeController with ChangeNotifier {
  final JobService _jobService = JobService();

  // State untuk loading
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // State untuk menyimpan data lowongan
  List<JobModel> _hotJobs = [];
  List<JobModel> get hotJobs => _hotJobs;

  List<JobModel> _recentJobs = [];
  List<JobModel> get recentJobs => _recentJobs;

  // State untuk menyimpan pesan error
  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  // Constructor: Langsung panggil fetchJobs saat controller dibuat
  HomeController() {
    fetchJobs();
  }

  // Fungsi utama untuk mengambil data dari service
  Future<void> fetchJobs() async {
    _isLoading = true;
    _errorMessage = ''; // Reset error setiap kali fetch
    notifyListeners(); // Beri tahu UI kalau loading dimulai

    try {
      // Panggil service untuk mendapatkan list JobModel
      List<JobModel> allJobs = await _jobService.getAvailableJobs();

      // Logika sederhana untuk membagi data:
      // Misal 3 job pertama jadi 'Hot Jobs', sisanya 'Recent Jobs'
      // Kamu bisa ubah logika ini sesuai kebutuhan (misal filter berdasarkan tanggal, dll)
      if (allJobs.isNotEmpty) {
        _hotJobs = allJobs.take(3).toList();
        // Ambil maksimal 5 job berikutnya untuk recent, atau semua sisa jika kurang dari 5
        _recentJobs = allJobs.skip(3).take(5).toList();
      } else {
        _hotJobs = [];
        _recentJobs = [];
      }

      print('HomeController: Fetched ${_hotJobs.length} hot jobs and ${_recentJobs.length} recent jobs.');

    } catch (e) {
      // Tangani error jika terjadi
      _errorMessage = "Failed to load jobs: $e";
       _hotJobs = []; // Kosongkan list jika error
       _recentJobs = [];
      print('HomeController: Error fetching jobs - $_errorMessage');
    } finally {
      // Apapun yang terjadi, set loading jadi false
       _isLoading = false;
       notifyListeners(); // Beri tahu UI kalau loading selesai (atau error)
    }
  }
}

