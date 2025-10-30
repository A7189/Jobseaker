// Model untuk ringkasan pelamar di dashboard HRD (list vertikal)
// Sesuaikan field jika backend mengirim data berbeda
import 'package:intl/intl.dart';

class ApplicantSummaryModel {
  final String id;
  final String name;
  final String? profilePicture; // Bisa URL atau path asset/local (opsional)
  final String positionApplied;
  final String applyDate;

  ApplicantSummaryModel({
    required this.id,
    required this.name,
    this.profilePicture,
    required this.positionApplied,
    required this.applyDate,
  });

   // Factory constructor dari JSON
   // Sesuaikan key JSON ('applicant_id', 'applicant_name', 'profile_pic', 'position_name', 'apply_date')
   factory ApplicantSummaryModel.fromJson(Map<String, dynamic> json) {
      // Helper format tanggal (opsional)
     String _formatApplyDate(dynamic dateValue) {
       if (dateValue == null) return 'N/A';
       try {
         DateTime parsed = DateTime.parse(dateValue.toString());
         // Contoh format: 29 Okt 2025
         return DateFormat('d MMM yyyy').format(parsed);
       } catch (e) { return dateValue.toString(); }
     }

     // Ambil data nested jika perlu (misal data pelamar ada di object 'user' atau 'society')
     Map<String, dynamic> applicantData = json['applicant'] ?? json['user'] ?? json['society'] ?? json;

    return ApplicantSummaryModel(
      id: (json['id'] ?? json['applicant_id'] ?? DateTime.now().millisecondsSinceEpoch.toString()).toString(),
      name: applicantData['name'] ?? 'Unknown Applicant',
      profilePicture: applicantData['profile_picture_url'] ?? applicantData['image'] ?? applicantData['photo'],
      // Ambil nama posisi dari object nested 'position' atau 'available_position' jika ada
      positionApplied: json['position']?['position_name']
                       ?? json['available_position']?['position_name']
                       ?? json['position_applied'] ?? 'N/A',
      applyDate: _formatApplyDate(json['apply_date'] ?? json['createdAt']), // Coba createdAt juga
    );
  }
}

// Tambahkan import intl jika belum ada di file ini
// import 'package:intl/intl.dart';
