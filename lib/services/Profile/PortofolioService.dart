
import 'dart:convert';
import 'dart:io'; // Untuk File
import 'package:http/http.dart' as http;
import 'package:mime/mime.dart'; // Untuk cek tipe file
import 'package:http_parser/http_parser.dart'; // Untuk MediaType di multipart
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ukk_jobsueeker/models/Profile/PortofolioModels.dart';
import 'package:ukk_jobsueeker/services/home/AuthServices.dart';
class PortfolioService {
  final String baseUrl = 'https://learn.smktelkom-mlg.sch.id/jobsheeker';
  static const String appKey = '441439f74c994f1c9641e7eb6cadd7ae12fa1e72';
  
  final AuthService _authService = AuthService(); // Untuk ambil token & user data

  // Helper untuk mengambil society_id dari user yang login
  Future<String?> _getSocietyId() async {
     final prefs = await SharedPreferences.getInstance();
     String? userString = prefs.getString('user'); // Ambil data user
     if (userString != null) {
       try {
         Map<String, dynamic> userData = jsonDecode(userString);
         // Asumsi 'id' di dalam 'user' adalah society_id
         // ATAU jika backend kirim 'society_id'
         String? societyId = (userData['society_id'] ?? userData['id'])?.toString();
         if (societyId != null) {
            print("PortfolioService: Found society_id: $societyId");
            return societyId;
         }
       } catch (e) {
         print("PortfolioService: Error decoding user data for society_id: $e");
       }
     }
     print("PortfolioService: society_id not found in SharedPreferences.");
     return null;
  }


  // 1. GET: /portofolios/society/{id}
  Future<List<PortfolioModel>> getPortfolio() async {
    final String? token = await _authService.getToken();
    final String? societyId = await _getSocietyId();

    if (token == null || societyId == null) {
      throw Exception('Not authenticated or Society ID not found.');
    }

    final url = Uri.parse('$baseUrl/portofolios/society/$societyId');
    final headers = {
      'Accept': 'application/json',
      'App-Key': appKey,
      'Authorization': 'Bearer $token',
    };

    print('--- Fetching Portfolio ---');
    print('URL: $url');

    try {
      final response = await http.get(url, headers: headers);
      print('Fetch Portfolio status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final dynamic decodedData = jsonDecode(response.body);
        List<dynamic> portfolioListJson = [];

        // Sesuaikan ekstraksi list
        if (decodedData is Map<String, dynamic> && decodedData['data'] is List) {
          portfolioListJson = decodedData['data'];
        } else if (decodedData is List) {
          portfolioListJson = decodedData;
        } else {
          print('Portfolio: Unexpected response format.'); return [];
        }

        List<PortfolioModel> portfolio = portfolioListJson
            .where((json) => json is Map<String, dynamic>)
            .map((json) => PortfolioModel.fromJson(json as Map<String, dynamic>))
            .toList();
        
        print('Successfully fetched ${portfolio.length} portfolio items.');
        return portfolio;
      } else {
        print('Failed to fetch portfolio: ${response.body}');
        throw Exception('Failed to load portfolio (Code: ${response.statusCode})');
      }
    } catch (e) {
      print('Error fetching portfolio: $e');
      throw Exception('Error connecting to server: $e');
    }
  }

  // 2. POST: /portofolios
  // Mengembalikan ID portofolio baru yang dibuat
  Future<String?> createPortfolio(String skill, String description) async {
    final String? token = await _authService.getToken();
    if (token == null) throw Exception('Token not found.');

    final url = Uri.parse('$baseUrl/portofolios');
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'App-Key': appKey,
      'Authorization': 'Bearer $token',
    };
    // Backend mungkin juga butuh society_id di body? Cek ke tim backend
    final body = jsonEncode({
      'skill': skill,
      'description': description,
    });

    print('--- Creating Portfolio Entry ---');
    print('URL: $url');
    print('Body: $body');

    try {
      final response = await http.post(url, headers: headers, body: body);
      print('Create Portfolio status: ${response.statusCode}');
      print('Create Portfolio body: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
         final data = jsonDecode(response.body);
         // Asumsi backend mengembalikan ID di 'id' atau 'data.id'
         String? newId = (data['id'] ?? data['data']?['id'])?.toString();
         if (newId != null) {
            print('Portfolio entry created. New ID: $newId');
            return newId;
         } else {
            print('Create portfolio success, but no ID returned.');
            return null; // Sukses tapi tidak dapat ID
         }
      } else {
        throw Exception('Failed to create portfolio entry (Code: ${response.statusCode})');
      }
    } catch (e) {
       print('Error creating portfolio: $e');
       throw Exception('Error: $e');
    }
  }


  // 3. UPDATE (PUT/POST) File: /portofolios/{id}
  Future<bool> uploadPortfolioFile(String portfolioId, String filePath) async {
     final String? token = await _authService.getToken();
     if (token == null) throw Exception('Token not found.');

     // Endpoint-mu adalah 'Update', jadi kita pakai PUT
     final url = Uri.parse('$baseUrl/portofolios/$portfolioId');
     
     // Cek tipe MIME file
     final mimeType = lookupMimeType(filePath) ?? 'application/octet-stream';
     final mediaType = MediaType.parse(mimeType);

     // Buat request multipart
     var request = http.MultipartRequest('PUT', url); // Ganti ke 'POST' jika PUT tidak bisa multipart
     
     // Tambahkan headers
     request.headers.addAll({
        'Accept': 'application/json',
        'App-Key': appKey,
        'Authorization': 'Bearer $token',
        // 'Content-Type' akan di-set otomatis oleh multipart
     });

     // Tambahkan file
     request.files.add(
       await http.MultipartFile.fromPath(
          'file', // Nama field di backend (sesuai database: 'file')
          filePath,
          contentType: mediaType,
       )
     );

     print('--- Uploading Portfolio File ---');
     print('URL: $url (Method: PUT/Multipart)');
     print('File: $filePath, MimeType: $mimeType');

     try {
        final streamedResponse = await request.send();
        final response = await http.Response.fromStream(streamedResponse);

        print('Upload File status: ${response.statusCode}');
        print('Upload File body: ${response.body}');

        return (response.statusCode >= 200 && response.statusCode < 300);
     } catch (e) {
        print('Error uploading file: $e');
        return false;
     }
  }


  // 4. DELETE: /portofolios/{id}
  Future<bool> deletePortfolio(String portfolioId) async {
     final String? token = await _authService.getToken();
     if (token == null) throw Exception('Token not found.');

     final url = Uri.parse('$baseUrl/portofolios/$portfolioId');
     final headers = {
        'Accept': 'application/json',
        'App-Key': appKey,
        'Authorization': 'Bearer $token',
     };

     print('--- Deleting Portfolio ---');
     print('URL: $url');

     try {
        final response = await http.delete(url, headers: headers);
        print('Delete Portfolio status: ${response.statusCode}');
        print('Delete Portfolio body: ${response.body}');
        return (response.statusCode >= 200 && response.statusCode < 300);
     } catch (e) {
       print('Error deleting portfolio: $e');
       return false;
     }
  }

}
