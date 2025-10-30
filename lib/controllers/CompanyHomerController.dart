import 'package:flutter/material.dart';
import 'package:ukk_jobsueeker/models/Applied/ApplicantSumary.dart';
import 'package:ukk_jobsueeker/models/Job/JobModels.dart';
// Import model dan service yang sudah kita buat
import 'package:ukk_jobsueeker/models/stats/CompanyStats.dart';
import 'package:ukk_jobsueeker/services/home/CompanyServices.dart'; // Import service baru

class CompanyHomeController with ChangeNotifier {
  final CompanyService _companyService = CompanyService();

  // State untuk data
  CompanyStatsModel? _stats;
  CompanyStatsModel? get stats => _stats;

  List<JobModel> _myJobs = []; // Daftar lowongan milik perusahaan
  List<JobModel> get myJobs => _myJobs;

  List<ApplicantSummaryModel> _recentApplicants = [];
  List<ApplicantSummaryModel> get recentApplicants => _recentApplicants;

  // State untuk UI
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  CompanyHomeController() {
    // Kita panggil fetchDashboardData dari initState di View
    // agar lebih terkontrol
    // fetchDashboardData();
  }

  // --- INI DIA FUNGSINYA ---
  Future<void> fetchDashboardData() async {
    _isLoading = true;
    _errorMessage = '';
    // Beri tahu UI (terutama jika refresh)
    notifyListeners();

    try {
      // Panggil semua 3 endpoint service secara paralel
      final results = await Future.wait([
        _companyService.getDashboardStats(), // Mengambil Statistik
        _companyService.getMyCreatedJobs(),   // Mengambil Lowongan (dari /my-company-created-positions)
        _companyService.getRecentApplicants(),// Mengambil Pelamar
      ]);

      // Periksa dan simpan hasil
      // Hasil 0: Statistik
      if (results[0] is CompanyStatsModel) {
        _stats = results[0] as CompanyStatsModel;
      } else {
        print("Warning: getDashboardStats did not return CompanyStatsModel");
      }

      // Hasil 1: Lowongan
      if (results[1] is List<JobModel>) {
        _myJobs = results[1] as List<JobModel>;
      } else {
         print("Warning: getMyCreatedJobs did not return List<JobModel>");
      }

      // Hasil 2: Pelamar
      if (results[2] is List<ApplicantSummaryModel>) {
        _recentApplicants = results[2] as List<ApplicantSummaryModel>;
      } else {
         print("Warning: getRecentApplicants did not return List<ApplicantSummaryModel>");
      }
      
      print('CompanyHomeController: Data fetched. Stats: ${_stats?.activeJobsCount}, Jobs: ${_myJobs.length}, Applicants: ${_recentApplicants.length}');

    } catch (e) {
      _errorMessage = e.toString();
      print('CompanyHomeController: Error fetching dashboard data - $_errorMessage');
      // Kosongkan data jika error
      _stats = null;
      _myJobs = [];
      _recentApplicants = [];
    } finally {
      _isLoading = false;
      notifyListeners(); // Beri tahu UI bahwa loading selesai
    }
  }
  // --- AKHIR FUNGSI ---
}

