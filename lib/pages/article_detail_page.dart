import 'package:flutter/material.dart';
import '../models/article.dart';
import 'package:url_launcher/url_launcher.dart';

class ArticleDetailPage extends StatelessWidget {
  Future<void> openOriginalArticle() async {
    final uri = Uri.tryParse(article.url);
    if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
      return;
    }
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  final Article article;

  const ArticleDetailPage({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Berita')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar berita
            if (article.imageUrl.isNotEmpty)
              Image.network(
                article.imageUrl,
                width: double.infinity,
                height: 240,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const SizedBox(
                    height: 200,
                    child: Center(child: Icon(Icons.broken_image, size: 60)),
                  );
                },
              ),

            // Judul berita
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                article.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // Sumber berita
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                article.sourceName,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Deskripsi berita
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                article.description.isEmpty
                    ? 'Deskripsi tidak tersedia.'
                    : article.description,
                style: const TextStyle(fontSize: 16, height: 1.5),
              ),
            ),
            ElevatedButton.icon(
              onPressed: openOriginalArticle,
              icon: const Icon(Icons.open_in_new),
              label: const Text('Baca Artikel Asli'),
            ),
          ],
        ),
      ),
    );
  }
}
