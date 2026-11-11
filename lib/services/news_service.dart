import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/article.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class NewsService {
  // Mengambil API Key dari file .env
  final String _apiKey = dotenv.env['NEWS_API_KEY'] ?? '';

  // Mengambil berita utama berdasarkan kategori
  Future<List<Article>> fetchTopHeadlines({String category = 'general'}) async {
    final uri = Uri.https('newsapi.org', '/v2/top-headlines', {
      'country': 'us',
      'category': category,
      'pageSize': '20',
      'apiKey': _apiKey,
    });

    return _getArticles(uri);
  }

  // Mencari berita berdasarkan kata kunci
  Future<List<Article>> searchArticles({required String query}) async {
    final uri = Uri.https('newsapi.org', '/v2/everything', {
      'q': query,
      'pageSize': '20',
      'sortBy': 'publishedAt',
    });

    return _getArticles(uri);
  }

  // Mengambil dan mengolah data berita dari API
  Future<List<Article>> _getArticles(Uri uri) async {
    if (_apiKey.isEmpty) {
      throw Exception('NEWS_API_KEY belum diatur. Periksa file .env.');
    }

    final response = await http.get(uri, headers: {'X-Api-Key': _apiKey});

    if (response.statusCode != 200) {
      throw Exception(
        'Permintaan berita gagal. Kode HTTP: ${response.statusCode}',
      );
    }
    final Map<String, dynamic> jsonData =
        jsonDecode(response.body) as Map<String, dynamic>;
    if (jsonData['status'] != 'ok') {
      throw Exception(
        jsonData['message'] ?? 'NewsAPI mengembalikan kesalahan.',
      );
    }
    final List<dynamic> results = jsonData['articles'] as List<dynamic>? ?? [];
    return results
        .map((item) => Article.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
