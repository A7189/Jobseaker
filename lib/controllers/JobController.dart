import 'package:flutter/material.dart';
import 'package:ukk_jobsueeker/models/Job/JobUploadModels.dart';
import 'package:ukk_jobsueeker/services/Job/JobServices.dart';

class JobController with ChangeNotifier {
  final JobService _jobService = JobService();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // --- Fungsi yang dipanggil oleh View (PARAMETER DIPERBARUI) ---
  Future<bool> submitNewJob({
    required String positionName, // Diubah dari 'position'
    required int capacity, // Ditambahkan
    required String description,
    required String submissionStartDate, // Ditambahkan
    required String submissionEndDate, // Ditambahkan
    // Field 'location', 'salary', 'jobType' dihapus
  }) async {
    _setLoading(true);

    // --- Membuat model data (FIELD DISESUAIKAN) ---
    JobUploadModel jobData = JobUploadModel(
      positionName: positionName,
      capacity: capacity,
      description: description,
      submissionStartDate: submissionStartDate,
      submissionEndDate: submissionEndDate,
    );
    // --- AKHIR PENYESUAIAN FIELD ---

    // Memanggil Service (ini tetap sama)
    bool success = await _jobService.uploadJob(jobData);

    _setLoading(false);
    return success;
  }
}