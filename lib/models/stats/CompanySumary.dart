// Model untuk ringkasan lowongan di dashboard HRD (list horizontal)
// Sesuaikan field jika backend mengirim data berbeda
import 'package:intl/intl.dart';

class CompanyJobSummaryModel {
  final String id;
  final String position;
  final int applicantsCount;
  final String endDate; // Asumsi backend kirim tanggal tutup

  CompanyJobSummaryModel({
    required this.id,
    required this.position,
    required this.applicantsCount,
    required this.endDate,
  });

  // Factory constructor dari JSON
  // Sesuaikan key JSON ('job_id', 'position_name', 'applicant_count', 'submission_end_date')
  factory CompanyJobSummaryModel.fromJson(Map<String, dynamic> json) {
     // Helper format tanggal (opsional, bisa juga di view)
     String _formatEndDate(dynamic dateValue) {
       if (dateValue == null) return 'N/A';
       try {
         DateTime parsed = DateTime.parse(dateValue.toString());
         // Contoh format: 30 Okt 2025
         return DateFormat('d MMM yyyy').format(parsed);
       } catch (e) { return dateValue.toString(); }
     }

    return CompanyJobSummaryModel(
      id: (json['id'] ?? json['job_id'] ?? DateTime.now().millisecondsSinceEpoch.toString()).toString(),
      position: json['position_name'] ?? json['position'] ?? 'No Position',
      applicantsCount: (json['applicants_count'] ?? json['applicants'] ?? 0) as int,
      endDate: _formatEndDate(json['submission_end_date'] ?? json['endDate']),
    );
  }
}

// Tambahkan import intl jika belum ada di file ini
// import 'package:intl/intl.dart';
