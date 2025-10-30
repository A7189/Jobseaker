// Tidak perlu import 'dart:convert' di sini lagi
// import 'dart:convert';

class JobUploadModel {
  // --- FIELDS DISESUAIKAN DENGAN POSTMAN ---
  final String positionName; // Diubah dari 'position'
  final int capacity; // Ditambahkan
  final String description;
  final String submissionStartDate; // Ditambahkan
  final String submissionEndDate; // Ditambahkan
  // Field 'location', 'salary', 'jobType' dihapus dari model upload

  JobUploadModel({
    required this.positionName,
    required this.capacity,
    required this.description,
    required this.submissionStartDate,
    required this.submissionEndDate,
  });

  // --- toJson() DIPERBAIKI ---
  // Sekarang mengembalikan Map, bukan String
  Map<String, dynamic> toJson() {
    return {
      // Pastikan nama key JSON ini persis sama dengan yang diminta backend
      'position_name': positionName,
      'capacity': capacity,
      'description': description,
      'submission_start_date': submissionStartDate,
      'submission_end_date': submissionEndDate,
    };
  }
  // --- AKHIR PERBAIKAN ---
}

