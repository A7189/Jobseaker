import 'package:intl/intl.dart';

class JobModel {
  final String id;
  // --- PERBAIKAN: Ambil data company dari Map nested ---
  final String companyName;
  final String? companyLogo; // Tetap bisa null
  final String companyAddress; // Ambil address dari company
  // --- AKHIR PERBAIKAN ---
  final String positionName;
  // final String location; // Lokasi sepertinya ada di company address
  final String? salary; // Tetap bisa null, backend sepertinya tidak kirim
  final String jobType; // Backend tidak kirim, kita beri default
  final String description;
  final String capacity;
  final String submissionStartDate;
  final String submissionEndDate;
  final String status; // Ambil dari root atau beri default 'active'

  JobModel({
    required this.id,
    required this.companyName,
    this.companyLogo,
    required this.companyAddress, // Tambah ke constructor
    required this.positionName,
    // required this.location,
    this.salary,
    required this.jobType,
    required this.description,
    required this.capacity,
    required this.submissionStartDate,
    required this.submissionEndDate,
    required this.status,
  });

  // Factory constructor dari JSON (Diperbaiki)
  factory JobModel.fromJson(Map<String, dynamic> json) {
    // Helper parsing tanggal (tetap sama)
    String _parseDate(dynamic dateValue) {
       if (dateValue == null) return 'N/A';
       try {
         DateTime parsedDate = DateTime.parse(dateValue.toString());
         return DateFormat('yyyy-MM-dd HH:mm:ss').format(parsedDate);
       } catch (e) { return dateValue.toString(); }
     }

    // --- PERBAIKAN: Ambil data company dari Map nested ---
    // Ambil objek company, beri default Map kosong jika null
    Map<String, dynamic> companyData = json['company'] is Map<String, dynamic>
        ? json['company'] as Map<String, dynamic>
        : {};
    // --- AKHIR PERBAIKAN ---

    return JobModel(
      id: (json['id'] ?? json['uuid'] ?? DateTime.now().millisecondsSinceEpoch.toString()).toString(),
      // --- PERBAIKAN: Ambil nama & alamat dari companyData ---
      companyName: companyData['name'] ?? 'Unknown Company',
      companyLogo: companyData['logo'] ?? companyData['image'], // Coba cari logo di dalam company
      companyAddress: companyData['address'] ?? 'Unknown Address', // Ambil address
      // --- AKHIR PERBAIKAN ---
      positionName: json['position_name'] ?? 'Unknown Position',
      // location: json['location'] ?? companyData['address'] ?? 'Unknown Location', // Lokasi utama pakai companyAddress saja
      salary: json['salary']?.toString(), // Tetap coba baca salary
      jobType: json['job_type'] ?? json['type'] ?? 'Full-time', // Beri default 'Full-time'
      description: json['description'] ?? '',
      capacity: (json['capacity'] ?? 0).toString(),
      submissionStartDate: _parseDate(json['submission_start_date']),
      submissionEndDate: _parseDate(json['submission_end_date']),
      status: json['status'] ?? 'active', // Default 'active' jika tidak ada
    );
  }
}

