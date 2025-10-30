import 'package:flutter/material.dart';
import 'package:ukk_jobsueeker/models/Applied/AppliedJob.dart';
import 'package:ukk_jobsueeker/services/Applied/AppliedService.dart';

class SavedController with ChangeNotifier {
  final AppliedJobService _appliedJobService = AppliedJobService();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<AppliedJobModel> _appliedJobs = [];
  List<AppliedJobModel> get appliedJobs => _appliedJobs;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  SavedController() {
    // Bisa fetch saat dibuat atau saat tab dibuka (tergantung kebutuhan)
     fetchAppliedJobs();
  }

  Future<void> fetchAppliedJobs() async {
    _isLoading = true;
    _errorMessage = '';
    // Hindari notifyListeners() di awal jika data sebelumnya ada,
    // agar list tidak hilang saat refresh
    if (_appliedJobs.isEmpty) {
       notifyListeners();
    }


    try {
      _appliedJobs = await _appliedJobService.getMyAppliedJobs();
       print('SavedController: Fetched ${_appliedJobs.length} applied jobs.');
    } catch (e) {
      _errorMessage = "Failed to load applied jobs: $e";
      _appliedJobs = []; // Kosongkan jika error
      print('SavedController: Error fetching applied jobs - $_errorMessage');
    } finally {
      _isLoading = false;
      notifyListeners(); // Selalu notify di akhir
    }
  }
}
