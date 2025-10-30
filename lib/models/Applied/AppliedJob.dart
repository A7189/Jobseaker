// Sesuaikan dengan data yang DIKIRIM backend dari /position-applied/me
// Ini adalah GABUNGAN dari position_applied, available_position, dan company

import 'package:intl/intl.dart';

class AppliedJobModel {
  final String appliedId; // ID dari tabel position_applied
  final String positionName;
  final String companyName;
  final String? companyLogo; // Bisa null
  final String location;
  final String applyDate; // Dari tabel position_applied
  final String status; // PENDING, ACCEPTED, REJECTED

  AppliedJobModel({
    required this.appliedId,
    required this.positionName,
    required this.companyName,
    this.companyLogo,
    required this.location,
    required this.applyDate,
    required this.status,
  });

  // Factory constructor dari JSON
  // PENTING: Sesuaikan key JSON ('position_applied_id', 'position_name', dll.)
  // dengan respons asli dari backend /position-applied/me!
  factory AppliedJobModel.fromJson(Map<String, dynamic> json) {
     // Helper untuk memastikan tanggal terformat dengan benar
     String _formatApplyDate(dynamic dateValue) {
       if (dateValue == null) return 'N/A';
       try {
         DateTime parsedDate = DateTime.parse(dateValue.toString());
         // Format tanggal yang lebih ramah (misal: Oct 27, 2025)
         return DateFormat('MMM d, yyyy').format(parsedDate);
       } catch (e) {
         return dateValue.toString(); // Fallback jika format tidak standar
       }
     }

    return AppliedJobModel(
      appliedId: (json['position_applied_id'] ?? json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString()).toString(),
      // Ambil data posisi dari objek nested 'position' atau 'available_position' jika ada
      positionName: json['position']?['position_name']
                  ?? json['available_position']?['position_name']
                  ?? json['position_name'] ?? 'Unknown Position',
      // Ambil data company dari objek nested 'company' jika ada
      companyName: json['position']?['company']?['name']
                   ?? json['available_position']?['company']?['name']
                   ?? json['company_name'] ?? 'Unknown Company',
      companyLogo: json['position']?['company']?['logo']
                   ?? json['available_position']?['company']?['logo']
                   ?? json['company_logo'] ?? json['image'],
      location: json['position']?['location']
                ?? json['available_position']?['location']
                ?? json['location'] ?? 'Unknown Location',
      applyDate: _formatApplyDate(json['apply_date']), // Gunakan helper
      status: json['status']?.toString().toUpperCase() ?? 'UNKNOWN', // Pastikan uppercase
    );
  }
}
