import 'dart:convert';
import 'package:ukk_jobsueeker/models/Job/JobModels.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ukk_jobsueeker/models/Job/JobUploadModels.dart';


class JobService {
  final String baseUrl = 'https://learn.smktelkom-mlg.sch.id/jobsheeker';
  final String uploadEndpoint = '/available-positions'; // Endpoint POST
  final String getJobsEndpoint = '/available-positions/active'; // Endpoint GET

  static const String appKey = '441439f74c994f1c9641e7eb6cadd7ae12fa1e72';

  // Helper untuk mengambil token (Hanya untuk GET)
  Future<String?> _getLoginToken() async {
    final prefs = await SharedPreferences.getInstance();
    // Pastikan key 'token' sama dengan yang disimpan di AuthService/LoginPage
    return prefs.getString('token');
  }

  // --- FUNGSI UPLOAD JOB (DIPERBAIKI) ---
  Future<bool> uploadJob(JobUploadModel jobData) async {
    // --- PERBAIKAN: KEMBALIKAN PENGAMBILAN TOKEN LOGIN ---
    final String? token = await _getLoginToken();
    if (token == null) {
      print('Upload failed: Token not found. (User not logged in?)');
      return false;
    }
    // --- AKHIR PERBAIKAN ---

    final url = Uri.parse(baseUrl + uploadEndpoint);
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'App-Key': appKey, // Tetap kirim App-Key
      // --- PERBAIKAN: Gunakan TOKEN LOGIN (JWT) ---
      'Authorization': 'Bearer $token', // <-- KUNCI PERBAIKAN
      // 'Authorization': 'Bearer $appKey', // <-- INI YANG SALAH
      // --- AKHIR PERBAIKAN ---
    };

    // Pastikan jobData.toJson() mengembalikan Map<String, dynamic>
    final Map<String, dynamic> bodyMap = jobData.toJson();
    final String body = jsonEncode(bodyMap);

    print('--- Uploading Job ---');
    print('URL: $url');
    print('Headers: $headers'); // Cek header Authorization di log
    print('Body BEFORE SENDING: $body');

    try {
      final response = await http.post(
        url,
        headers: headers,
        body: body,
      );

      print('Upload response status code: ${response.statusCode}');
      print('Upload response body: ${response.body}');

      // Anggap sukses jika status code 2xx
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return true;
      } else {
        print('Failed to upload job. Status code: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('Error during job upload: $e');
      return false;
    }
  }
  // --- AKHIR FUNGSI UPLOAD JOB ---


  // --- Fungsi GET Lowongan (Tetap pakai token login) ---
  // (Asumsi GET /active butuh token login)
  Future<List<JobModel>> getAvailableJobs() async {
    final String? token = await _getLoginToken();
    if (token == null) {
      print('JobService Error (getAvailableJobs): Token not found.');
      return [];
    }

    final url = Uri.parse(baseUrl + getJobsEndpoint);
    final headers = {
      'Accept': 'application/json',
      'App-Key': appKey,
      'Authorization': 'Bearer $token', // GET tetap pakai token login
    };

    print('--- Fetching Jobs ---');
    print('URL: $url');
    print('Headers: $headers');

    try {
      final response = await http.get(url, headers: headers);
      print('Fetch jobs status code: ${response.statusCode}');

      if (response.statusCode == 200) {
        // ... (Logika parsing JSON tetap sama) ...
        final dynamic decodedData = jsonDecode(response.body);
        List<dynamic> jobListJson = [];
        if (decodedData is Map<String, dynamic>) {
           if (decodedData['data'] is List) jobListJson = decodedData['data'];
           else if (decodedData['positions'] is List) jobListJson = decodedData['positions'];
           else if (decodedData['jobs'] is List) jobListJson = decodedData['jobs'];
           else { print('JobService Warning: Response is Map but known list keys not found.'); return []; }
        } else if (decodedData is List) {
           jobListJson = decodedData;
        } else { print('JobService Error: Unexpected response format.'); return []; }

        List<JobModel> jobs = [];
        for (var jsonItem in jobListJson) {
           if (jsonItem is Map<String, dynamic>) {
              try { jobs.add(JobModel.fromJson(jsonItem)); }
              catch (e) { print("Error parsing job JSON: $e \nJSON: $jsonItem"); }
           }
        }
        print('JobService: Successfully fetched ${jobListJson.length} entries, parsed ${jobs.length} jobs.');
        return jobs;
      } else {
        print('Failed to fetch jobs. Status code: ${response.statusCode}, Body: ${response.body}');
        return [];
      }
    } catch (e) {
      print('Error during fetching jobs: $e');
      return [];
    }
  }
}

