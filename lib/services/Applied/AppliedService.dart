import 'dart:convert';
import 'package:ukk_jobsueeker/models/Applied/AppliedJob.dart';
import 'package:ukk_jobsueeker/services/home/AuthServices.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';


class AppliedJobService {
  final String baseUrl = 'https://learn.smktelkom-mlg.sch.id/jobsheeker';
  final String myApplicationsEndpoint = '/position-applied/me'; // Endpoint dari kamu
  static const String appKey = '441439f74c994f1c9641e7eb6cadd7ae12fa1e72';
  final AuthService _authService = AuthService(); // Untuk ambil token

  Future<List<AppliedJobModel>> getMyAppliedJobs() async {
    final String? token = await _authService.getToken();
    if (token == null) {
      print('Failed to get applied jobs: Token not found.');
      // throw Exception('Authentication token not found. Please log in.');
      return []; // Kembalikan list kosong jika tidak ada token
    }

    final url = Uri.parse(baseUrl + myApplicationsEndpoint);
    final headers = {
      'Accept': 'application/json',
      'App-Key': appKey,
      'Authorization': 'Bearer $token', // Kirim token user
    };

    print('--- Fetching My Applied Jobs ---');
    print('URL: $url');
    print('Headers: $headers');

    try {
      final response = await http.get(url, headers: headers);

      print('Fetch applied jobs status code: ${response.statusCode}');
      // print('Fetch applied jobs response body: ${response.body}'); // Hati-hati, bisa panjang

      if (response.statusCode == 200) {
        final dynamic decodedData = jsonDecode(response.body);

        List<dynamic> appliedListJson = [];
        // Sesuaikan dengan struktur response backend
        if (decodedData is Map<String, dynamic> && decodedData['data'] is List) {
          appliedListJson = decodedData['data'];
        } else if (decodedData is List) {
          appliedListJson = decodedData;
        } else {
          print('Unexpected response format for applied jobs list.');
          return [];
        }

        List<AppliedJobModel> appliedJobs = appliedListJson
            .where((json) => json is Map<String, dynamic>)
            .map((json) => AppliedJobModel.fromJson(json as Map<String, dynamic>))
            .toList();

        print('Successfully fetched and parsed ${appliedJobs.length} applied jobs.');
        return appliedJobs;
      } else {
        print('Failed to fetch applied jobs. Status code: ${response.statusCode}');
        print('Response body: ${response.body}');
        return [];
      }
    } catch (e) {
      print('Error during fetching applied jobs: $e');
      return [];
    }
  }
}
