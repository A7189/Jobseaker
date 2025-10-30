
import 'package:intl/intl.dart';

class UserProfileModel {
  final String userId; // Dari tabel 'users' (FK di 'society')
  final String societyId; // Dari tabel 'society' (PK)
  final String name;
  final String email; // Dari tabel 'users'
  final String? address; // Bisa null
  final String? phone; // Bisa null
  final String? dateOfBirth; // Bisa null (format 'yyyy-MM-dd' dari _parseDate)
  final String? gender; // Bisa null
  final String? profilePictureUrl; // Bisa URL network atau path lokal

  UserProfileModel({
    required this.userId,
    required this.societyId,
    required this.name,
    required this.email,
    this.address,
    this.phone,
    this.dateOfBirth,
    this.gender,
    this.profilePictureUrl,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    // Ambil data user dari objek 'user' jika ada, atau dari root
    Map<String, dynamic> userData = json['user'] is Map ? json['user'] : json;
    // Ambil data society dari objek 'society' jika ada, atau dari root
    Map<String, dynamic> societyData =
        json['society'] is Map ? json['society'] : json;

    // Helper untuk parsing tanggal, handle null atau format salah
    String _parseDate(dynamic dateValue) {
      if (dateValue == null) return ''; // Kembalikan string kosong jika null
      try {
        // Coba parse langsung jika format sudah YYYY-MM-DD
        if (dateValue is String &&
            RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(dateValue)) {
          return dateValue;
        }
        // Jika tidak, coba parse sebagai DateTime
        DateTime parsedDate = DateTime.parse(dateValue.toString());
        // Format yang lebih umum YYYY-MM-DD
        // DateFormat sudah dikenali karena ada import di atas
        return DateFormat('yyyy-MM-dd').format(parsedDate);
      } catch (e) {
        print("Error parsing date: $dateValue - $e");
        return dateValue.toString(); // Kembalikan string asli jika gagal
      }
    }

    return UserProfileModel(
      // Pastikan konversi ke String aman
      userId: (userData['id'] ?? userData['user_id'] ?? '').toString(),
      societyId: (societyData['id'] ?? societyData['society_id'] ?? '').toString(),
      name: societyData['name'] ?? userData['name'] ?? 'No Name',
      email: userData['email'] ?? 'No Email',
      address: societyData['address']?.toString(), // Konversi ke String jika ada
      phone: societyData['phone']?.toString(),
      dateOfBirth: _parseDate(societyData['date_of_birth']), // Gunakan helper
      gender: societyData['gender']?.toString(),
      // Ambil URL gambar dari JSON
      profilePictureUrl: userData['profile_picture_url']?.toString() ??
          societyData['profile_picture_url']?.toString(),
    );
  }

  // toJsonForUpdate() untuk mengirim data update ke backend
  Map<String, dynamic> toJsonForUpdate() {
    return {
      'name': name,
      'address': address,
      'phone': phone,
      'date_of_birth': dateOfBirth, // Kirim format 'yyyy-MM-dd'
      'gender': gender,
      // Gambar biasanya diupload terpisah
    };
  }
}

