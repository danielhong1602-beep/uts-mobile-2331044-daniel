// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/movie.dart';

class ApiService {
  final String baseUrl = 'https://api.tvmaze.com';

  Future<List<Movie>> fetchMovies({String query = 'action'}) async {
    await Future.delayed(const Duration(seconds: 3));
    final prefs = await SharedPreferences.getInstance();
    final url = Uri.parse('$baseUrl/search/shows?q=$query');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        // UPGRADE: Simpan memori dengan nama spesifik sesuai filternya (misal: cache_action, cache_comedy)
        prefs.setString('cache_$query', response.body);
        return _parseMovies(response.body);
      } else {
        throw Exception('Gagal menghubungi server.');
      }
    } catch (e) {
      // Saat offline, aplikasi akan mencari memori KHUSUS untuk filter yang sedang diklik
      final cachedData = prefs.getString('cache_$query');

      if (cachedData != null) {
        // Jika sebelumnya sudah pernah buka filter ini pakai internet, tampilkan datanya
        return _parseMovies(cachedData);
      }

      // Jika belum pernah buka filter ini dan internet mati, tampilkan layar ERROR seperti kawanmu!
      throw Exception(
        'Anda sedang offline. Silakan periksa koneksi internet Anda.',
      );
    }
  }

  List<Movie> _parseMovies(String responseBody) {
    final parsed = jsonDecode(responseBody) as List;
    return parsed.map((json) => Movie.fromJson(json)).toList();
  }
}
