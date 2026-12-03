import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../models/article.dart';

class NewsService {
  String get _apiKey {
    try {
      return dotenv.env['NEWS_API_KEY'] ?? '';
    } catch (_) {
      return '';
    }
  }

  /// Mengambil berita utama berdasarkan kategori.
  Future<List<Article>> fetchTopHeadlines({String category = 'general'}) async {
    final uri = Uri.https('newsapi.org', '/v2/top-headlines', {
      'country': 'us',
      'category': category,
      'pageSize': '24',
      'apiKey': _apiKey,
    });

    return _getArticles(uri);
  }

  /// Mencari berita berdasarkan kata kunci.
  Future<List<Article>> searchArticles({required String query}) async {
    final uri = Uri.https('newsapi.org', '/v2/everything', {
      'q': query,
      'pageSize': '24',
      'sortBy': 'publishedAt',
    });

    return _getArticles(uri);
  }

  Future<List<Article>> _getArticles(Uri uri) async {
    if (_apiKey.isEmpty || _apiKey == 'your_api_key_here') {
      throw Exception('NEWS_API_KEY belum diatur. Periksa file .env.');
    }

    final response = await http
        .get(uri, headers: {'X-Api-Key': _apiKey})
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      String detail = '';
      try {
        final errJson = jsonDecode(response.body) as Map<String, dynamic>;
        detail = (errJson['message'] as String?) ?? '';
      } catch (_) {}

      if (response.statusCode == 401) {
        throw Exception('API Key tidak valid atau belum aktif (HTTP 401).');
      }
      if (response.statusCode == 426) {
        throw Exception(
          'Paket Developer NewsAPI hanya mengizinkan akses browser dari localhost (HTTP 426).',
        );
      }
      if (response.statusCode == 429) {
        throw Exception(
          'Batas permintaan harian API telah tercapai (HTTP 429).',
        );
      }

      throw Exception(
        detail.isNotEmpty
            ? 'Gagal mengambil berita (${response.statusCode}): $detail'
            : 'Permintaan berita gagal. Kode HTTP: ${response.statusCode}',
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
        .where((article) => article.isValid)
        .toList();
  }

  /// Berita contoh untuk mode demo jika API tidak tersedia / dibatasi CORS.
  List<Article> getSampleArticles({String category = 'general'}) {
    final now = DateTime.now().toUtc();
    String isoAgo(Duration d) => now.subtract(d).toIso8601String();

    final allSamples = <String, List<Article>>{
      'general': [
        Article(
          title:
              'Transformasi Ekonomi Digital Asia Tenggara Diproyeksikan Tumbuh Pesat Tahun Ini',
          description:
              'Laporan terbaru menyoroti percepatan adopsi kecerdasan buatan, pembayaran digital, dan infrastruktur cloud di kawasan regional.',
          content:
              'Pertumbuhan ekonomi digital di kawasan Asia Tenggara menunjukkan ketahanan yang kuat di tengah dinamika global. Para analis mencatat investasi pada infrastruktur pusat data serta layanan keuangan berbasis cloud menjadi pendorong utama ekspansi sektor teknologi sepanjang tahun ini.',
          author: 'Tim Redaksi Ekonomi',
          imageUrl:
              'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?auto=format&fit=crop&w=1200&q=80',
          sourceName: 'Warta Global',
          publishedAt: isoAgo(const Duration(minutes: 35)),
          url: 'https://newsapi.org',
        ),
        Article(
          title:
              'Inovasi Energi Terbarukan Mulai Menggantikan Pembangkit Konvensional di Kota Besar',
          description:
              'Jaringan panel surya terpadu dan baterai penyimpanan skala utilitas kini mampu memasok kebutuhan listrik jam puncak.',
          content:
              'Sejumlah kota metropolitan mulai mengoperasikan sistem microgrid berbasis energi surya dan penyimpanan baterai berkapasitas tinggi untuk menekan emisi karbon sekaligus menjaga stabilitas pasokan listrik.',
          author: 'Raka Pratama',
          imageUrl:
              'https://images.unsplash.com/photo-1509391366360-2e959784a276?auto=format&fit=crop&w=1000&q=80',
          sourceName: 'Kompas Dunia',
          publishedAt: isoAgo(const Duration(hours: 2)),
          url: 'https://newsapi.org',
        ),
        Article(
          title:
              'Sistem Transportasi Publik Cerdas Uji Coba Jadwal Otomatis Berbasis AI',
          description:
              'Pengaturan armada secara real-time berhasil memangkas waktu tunggu penumpang hingga 24 persen pada jam sibuk.',
          content:
              'Otoritas transportasi meluncurkan sistem penjadwalan dinamis yang membaca kepadatan penumpang melalui sensor stasiun dan menyesuaikan frekuensi perjalanan secara otomatis.',
          author: 'Nadia Kusuma',
          imageUrl:
              'https://images.unsplash.com/photo-1544620347-c4fd4a3d5957?auto=format&fit=crop&w=1000&q=80',
          sourceName: 'Metro Daily',
          publishedAt: isoAgo(const Duration(hours: 3, minutes: 20)),
          url: 'https://newsapi.org',
        ),
        Article(
          title:
              'Standar Baru Keamanan Siber Diterapkan untuk Layanan Perbankan dan Pemerintahan',
          description:
              'Otentikasi berlapis dan enkripsi ujung-ke-ujung menjadi kewajiban guna melindungi data pribadi pengguna.',
          content:
              'Regulator menerbitkan kerangka kerja ketahanan siber terbaru yang mewajibkan audit keamanan berkala serta pemulihan bencana digital dalam hitungan menit.',
          author: 'Dimas Aditya',
          imageUrl:
              'https://images.unsplash.com/photo-1550751827-4bd374c3f58b?auto=format&fit=crop&w=1000&q=80',
          sourceName: 'Tekno Media',
          publishedAt: isoAgo(const Duration(hours: 5)),
          url: 'https://newsapi.org',
        ),
        Article(
          title:
              'Arsitektur Hijau Jadi Tren Utama Pembangunan Perkantoran Modern 2026',
          description:
              'Desain bangunan hemat energi dengan ventilasi alami dan taman vertikal kini diminati pengembang komersial.',
          content:
              'Selain mengurangi konsumsi energi pendingin ruangan hingga 35 persen, konsep ruang terbuka hijau di dalam gedung terbukti meningkatkan kenyamanan kerja.',
          author: 'Siti Rahma',
          imageUrl:
              'https://images.unsplash.com/photo-1497366216548-37526070297c?auto=format&fit=crop&w=1000&q=80',
          sourceName: 'Properti Kini',
          publishedAt: isoAgo(const Duration(hours: 7)),
          url: 'https://newsapi.org',
        ),
        Article(
          title:
              'Kolaborasi Universitas dan Industri Lahirkan Riset Material Ramah Lingkungan',
          description:
              'Kemasan biodegradable berbahan limbah pertanian siap diproduksi massal dalam dua kuartal ke depan.',
          content:
              'Para peneliti berhasil memformulasikan bioplastik yang dapat terurai sempurna dalam tanah kurang dari 60 hari dengan biaya produksi kompetitif.',
          author: 'Bagus Santoso',
          imageUrl:
              'https://images.unsplash.com/photo-1532187863486-abf9dbad1b69?auto=format&fit=crop&w=1000&q=80',
          sourceName: 'Sains Nusantara',
          publishedAt: isoAgo(const Duration(hours: 9)),
          url: 'https://newsapi.org',
        ),
        Article(
          title:
              'Festival Film Independen Catat Rekor Penonton Terbanyak dalam Lima Tahun Terakhir',
          description:
              'Karya sineas muda bertema dokumenter lingkungan dan drama keluarga mendominasi daftar nominasi utama.',
          content:
              'Antusiasme penonton terhadap sinema independen meningkat signifikan seiring kemudahan distribusi dan kualitas produksi yang kian bersaing di panggung internasional.',
          author: 'Clara Wijaya',
          imageUrl:
              'https://images.unsplash.com/photo-1489599849927-2ee91cede3ba?auto=format&fit=crop&w=1000&q=80',
          sourceName: 'Budaya & Seni',
          publishedAt: isoAgo(const Duration(hours: 12)),
          url: 'https://newsapi.org',
        ),
        Article(
          title:
              'Tim Nasional Siapkan Strategi Baru Jelang Turnamen Regional Bulan Depan',
          description:
              'Pemusatan latihan intensif fokus pada transisi cepat dan ketahanan fisik pemain di babak kedua.',
          content:
              'Pelatih kepala menyatakan seluruh skuad dalam kondisi prima setelah menjalani rangkaian laga uji coba melawan tim-tim papan atas kawasan.',
          author: 'Fajar Ramadhan',
          imageUrl:
              'https://images.unsplash.com/photo-1574629810360-7efbbe195018?auto=format&fit=crop&w=1000&q=80',
          sourceName: 'Arena Olahraga',
          publishedAt: isoAgo(const Duration(hours: 15)),
          url: 'https://newsapi.org',
        ),
      ],
    };

    return allSamples[category] ?? allSamples['general']!;
  }
}
