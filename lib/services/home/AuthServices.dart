import 'dart:convert'; // Untuk jsonDecode dan jsonEncode
import 'package:http/http.dart' as http; // Import http
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ukk_jobsueeker/models/Profile/SocietyProfileModels.dart';

class AuthService {
  // --- KONSTANTA API ---
  final String baseUrl = 'https://learn.smktelkom-mlg.sch.id/jobsheeker';
  final String loginEndpoint = '/auth'; // Endpoint login
  final String profileEndpoint = '/societies/me'; // Endpoint profil society
  static const String appKey = '441439f74c994f1c9641e7eb6cadd7ae12fa1e72';
  // --- AKHIR KONSTANTA ---

  // Key untuk SharedPreferences
  static const String _tokenKey = 'token';
  static const String _userKey = 'user'; // Key untuk simpan data user (JSON String)

  // --- FUNGSI LOGIN UTAMA ---
  Future<Map<String, String>> login(String email, String password) async {
    final url = Uri.parse(baseUrl + loginEndpoint);
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'App-Key': appKey,
    };
    final body = jsonEncode({
      "email": email.trim(),
      "password": password.trim(),
    });

    print("AuthService: Attempting login for $email");

    try {
      final response = await http.post(url, headers: headers, body: body);

      print('AuthService Login STATUS CODE: ${response.statusCode}');
      print('AuthService Login BODY: ${response.body}');

      dynamic data;
      try {
        data = jsonDecode(response.body);
      } catch (e) {
        data = {"message": "Invalid server response"};
      }

      bool httpSuccess = response.statusCode >= 200 && response.statusCode < 300;

      if (httpSuccess && data is Map<String, dynamic>) {
        String token = '';
        Map<String, dynamic> user = {};
        String? role; // <-- Buat jadi nullable (bisa null)

        // 1. Ambil Token
        token = (data['token'] ?? data['access_token'] ?? '') as String;
        if (token.isEmpty && data['data'] is Map) {
          token =
              (data['data']['token'] ?? data['data']['access_token'] ?? '')
                  as String;
        }

        // 2. Ambil Role (Sangat Penting)
        var rawRole = data['role'] ?? data['data']?['role'] ?? data['user']?['role'];
        if (rawRole != null) {
          role = rawRole.toString().toLowerCase();
        }

        // 3. Ambil Objek User (AMAN)
        if (data['user'] is Map) {
          user = Map<String, dynamic>.from(data['user']);
        } else if (data['data']?['user'] is Map) {
          user = Map<String, dynamic>.from(data['data']['user']);
        }

        // Pastikan 'email' dan 'role' ada di objek user yang disimpan
        if (!user.containsKey('email')) user['email'] = email;
        if (!user.containsKey('role') && role != null) user['role'] = role;

        // 4. Periksa Token dan Simpan
        if (token.isNotEmpty) {
          await _saveToken(token); // Simpan token
          await _saveUser(user); // Simpan data user
          print("AuthService: Login successful. Role found: $role");
          
          // PERHATIAN: Jika role null, default ke 'society'. Ini bisa jadi bug logika
          // jika user 'company' tapi API tidak kirim role.
          if (role == null) {
             print("AuthService WARNING: Role is null, defaulting to 'society'.");
          }
          return {'status': 'success', 'role': role ?? 'society'};

        }
      }

      // Jika gagal (HTTP error atau token tidak ada)
      final message =
          (data is Map && (data['message'] ?? data['msg'] ?? data['error']) != null)
              ? (data['message'] ?? data['msg'] ?? data['error']).toString()
              : 'Login failed! Please check credentials.';
      print("AuthService: Login failed. $message");
      return {'status': 'error', 'message': message};
    } catch (e) {
      print("AuthService: Error connecting to server: $e");
      return {'status': 'error', 'message': 'Error connecting to server: $e'};
    }
  }
  // --- AKHIR FUNGSI LOGIN ---

  // Fungsi untuk menyimpan token (private)
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    print('AuthService: Token saved.');
  }

  // Fungsi untuk menyimpan data user (private)
  Future<void> _saveUser(Map<String, dynamic> userMap) async {
    final prefs = await SharedPreferences.getInstance();
    String userString = jsonEncode(userMap);
    await prefs.setString(_userKey, userString);
    print('AuthService: User data saved.');
  }

  // Fungsi untuk mengambil token (dipakai service lain)
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // Fungsi untuk mengambil email (dipakai CompanyHomeController)
  Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    String? userString = prefs.getString(_userKey);

    if (userString != null) {
      try {
        Map<String, dynamic> userData = Map<String, dynamic>.from(jsonDecode(userString));
        if (userData.containsKey('email')) {
          print("AuthService: Email found: ${userData['email']}");
          // (PERBAIKAN AMAN)
          return userData['email']?.toString();
        } else {
          print("AuthService Error: 'email' key not found in user data.");
          return null;
        }
      } catch (e) {
        print("AuthService Error: Failed to decode user data. $e");
        return null;
      }
    }
    print("AuthService Error: User data not found in SharedPreferences.");
    return null;
  }

  // Fungsi untuk menghapus token (untuk logout)
  Future<void> deleteToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
    print('AuthService: Token and user data removed (logout).');
  }

  // --- Fungsi GET & PUT Profil Society (PERBAIKAN) ---
  Future<UserProfileModel?> getUserProfile() async {
    final String? token = await getToken();
    if (token == null) {
      print('Failed to get profile: Token not found.');
      return null;
    }
    final url = Uri.parse(baseUrl + profileEndpoint);
    final headers = {
      'Accept': 'application/json',
      'App-Key': appKey,
      'Authorization': 'Bearer $token',
    };
    print('--- Fetching User Profile ---');
    try {
      final response = await http.get(url, headers: headers);
      
      if (response.statusCode == 200) {
        // (PERBAIKAN AMAN)
        final Map<String, dynamic> data = Map<String, dynamic>.from(jsonDecode(response.body));
        
        Map<String, dynamic> profileData;
        
        if (data.containsKey('data') && data['data'] is Map) {
          profileData = Map<String, dynamic>.from(data['data']);
        } else {
          profileData = data;
        }
        
        print('Successfully fetched profile.');
        return UserProfileModel.fromJson(profileData);

      } else {
        print(
            'Failed to fetch profile. Status: ${response.statusCode}, Body: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error fetching profile: $e');
      return null;
    }
  }

  Future<bool> updateUserProfile(UserProfileModel updatedProfile) async {
    final String? token = await getToken();
    if (token == null) {
      print('Failed to update profile: Token not found.');
      return false;
    }
    final url = Uri.parse(baseUrl + profileEndpoint);
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'App-Key': appKey,
      'Authorization': 'Bearer $token',
    };
    final String body = jsonEncode(updatedProfile.toJsonForUpdate());
    print('--- Updating User Profile ---');
    try {
      final response = await http.put(url, headers: headers, body: body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        print('Profile updated successfully.');
        return true;
      } else {
        print(
            'Failed to update profile. Status: ${response.statusCode}, Body: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error updating profile: $e');
      return false;
    }
  }
}