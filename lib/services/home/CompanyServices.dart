import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ukk_jobsueeker/models/Applied/ApplicantSumary.dart';
import 'package:ukk_jobsueeker/models/Job/JobModels.dart';
import 'package:ukk_jobsueeker/models/stats/CompanyStats.dart';
import 'package:ukk_jobsueeker/services/home/AuthServices.dart';

class CompanyService {
  final String baseUrl = 'https://learn.smktelkom-mlg.sch.id/jobsheeker';
  static const String appKey = '441439f74c994f1c9641e7eb6cadd7ae12fa1e72';

  // --- PERBAIKAN: Gunakan endpoint yang benar ---
  // Endpoint untuk mengambil lowongan yang dibuat oleh HRD (company)
  final String myJobsEndpoint = '/available-positions'; // <-- DIPERBAIKI (sesuai konfirmasimu)
  // --- AKHIR PERBAIKAN ---

  // Endpoint yang (mungkin) belum ada
  final String statsEndpoint = '/my-company/dashboard-stats'; // Contoh (Masih placeholder)
  // Endpoint untuk pelamar (base path, tapi belum dipakai di service ini)
  final String applicantsEndpoint = '/position-applied';

  // Kita pakai AuthService untuk ambil token
  final AuthService _authService = AuthService();

  // --- 1. FUNGSI STATISTIK (Dimatikan Sementara) ---
  Future<CompanyStatsModel> getDashboardStats() async {
    print('--- Fetching Company Stats (DIMATIKAN SEMENTARA) ---');
    print('--- Backend endpoint "$statsEndpoint" belum ada (404) ---');
    // Kembalikan data default agar tidak error 404
    await Future.delayed(const Duration(milliseconds: 100)); // Simulasi network delay
    return CompanyStatsModel(activeJobsCount: 0, newApplicantsCount: 0);

    /*
    // --- KODE ASLI (Jangan dipakai sebelum endpoint siap) ---
    final String? token = await _authService.getToken();
    if (token == null) throw Exception('Token not found. Please log in.');
    final url = Uri.parse(baseUrl + statsEndpoint);
    final headers = { ... 'Authorization': 'Bearer $token' ... };
    try {
      final response = await http.get(url, headers: headers);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final statsData = (data['data'] is Map ? data['data'] : data) as Map<String, dynamic>;
        return CompanyStatsModel.fromJson(statsData);
      } else {
        return CompanyStatsModel(activeJobsCount: 0, newApplicantsCount: 0); // Kembalikan default
      }
    } catch (e) {
       return CompanyStatsModel(activeJobsCount: 0, newApplicantsCount: 0); // Kembalikan default
    }
    */
  }

  // --- 2. FUNGSI MENGAMBIL LOWONGAN (Endpoint Diperbaiki) ---
  Future<List<JobModel>> getMyCreatedJobs() async {
    final String? token = await _authService.getToken();
    if (token == null) {
       print('Error fetching my jobs: Token not found.');
       throw Exception('Token not found. Please log in.');
    }

    // --- Menggunakan endpoint '/available-positions' ---
    final url = Uri.parse(baseUrl + myJobsEndpoint);
    // --- AKHIR ---
    
    final headers = {
      'Accept': 'application/json',
      'App-Key': appKey,
      'Authorization': 'Bearer $token', // Token HRD akan memfilter hasilnya
    };

    print('--- Fetching My Created Jobs (using /available-positions) ---');
    print('URL: $url');

    try {
      final response = await http.get(url, headers: headers);
      print('Fetch My Jobs status code: ${response.statusCode}');

      if (response.statusCode == 200) {
        final dynamic decodedData = jsonDecode(response.body);
        List<dynamic> jobListJson = [];
        
        // Logika ekstraksi list
        if (decodedData is Map<String, dynamic>) {
           if (decodedData['data'] is List) jobListJson = decodedData['data'];
           else if (decodedData['positions'] is List) jobListJson = decodedData['positions'];
           else if (decodedData['jobs'] is List) jobListJson = decodedData['jobs'];
           else { print('My Jobs: Response is Map but "data", "positions", or "jobs" key not found.'); return []; }
        } else if (decodedData is List) {
           jobListJson = decodedData;
        } else { print('My Jobs: Unexpected response format.'); return []; }

        // Parsing
        List<JobModel> jobs = jobListJson
            .where((json) => json is Map<String, dynamic>)
            .map((json) {
                try { return JobModel.fromJson(json as Map<String, dynamic>); }
                catch (e) { print("Error parsing *my* job JSON: $e \nJSON: $json"); return null; }
            })
            .where((job) => job != null)
            .cast<JobModel>()
            .toList();
        
        print('Successfully fetched ${jobs.length} created jobs.');
        return jobs;
      } else {
        print('Failed to fetch my jobs: ${response.body}');
        throw Exception('Failed to load created jobs (Code: ${response.statusCode})');
      }
    } catch (e) {
      print('Error fetching my jobs: $e');
      throw Exception('Error connecting to server: $e');
    }
  }

  // --- 3. FUNGSI PELAMAR TERBARU (Dimatikan Sementara) ---
  // Endpoint /position-applied?available_position_id=... tidak cocok
  // untuk summary dashboard (yang butuh pelamar terbaru dari SEMUA job).
  // Kita butuh endpoint baru dari backend untuk ini (misal: /my-company/recent-applicants).
  Future<List<ApplicantSummaryModel>> getRecentApplicants() async {
     print('--- Fetching Recent Applicants (DIMATIKAN SEMENTARA) ---');
     print('--- Backend endpoint untuk summary pelamar terbaru (misal: /my-company/recent-applicants) belum ada. ---');
    // Kembalikan data default agar tidak error 404
    await Future.delayed(const Duration(milliseconds: 100)); // Simulasi network delay
    return []; // Kembalikan list kosong

    /*
    // --- KODE ASLI (Jangan dipakai sebelum endpoint siap) ---
    final String? token = await _authService.getToken();
    if (token == null) throw Exception('Token not found. Please log in.');
    final url = Uri.parse(baseUrl + '/my-company/recent-applicants'); // <-- Ini endpoint yg kita butuhkan
    final headers = { ... 'Authorization': 'Bearer $token' ... };
    try {
       final response = await http.get(url, headers: headers);
       if (response.statusCode == 200) { ... (parsing data) ... }
       else { ... }
    } catch (e) { ... }
    // --- AKHIR KODE ASLI ---
    */
  }
}

