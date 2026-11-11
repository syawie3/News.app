
import 'package:flutter/material.dart';
import '../models/article.dart';
import '../services/news_service.dart';
import 'article_detail_page.dart';

class NewsPage extends StatefulWidget {
  const NewsPage({super.key});

  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  final TextEditingController _localFilterController =
      TextEditingController();

  String _localKeyword = '';

  // Service untuk mengambil berita
  final NewsService _newsService = NewsService();

  late Future<List<Article>> _newsFuture;

  // Kategori berita yang dipilih
  String _selectedCategory = 'general';

  // Daftar kategori berita
  final List<Map<String, String>> _categories = [
    {'label': 'Umum', 'value': 'general'},
    {'label': 'Bisnis', 'value': 'business'},
    {'label': 'Hiburan', 'value': 'entertainment'},
    {'label': 'Kesehatan', 'value': 'health'},
    {'label': 'Sains', 'value': 'science'},
    {'label': 'Olahraga', 'value': 'sports'},
    {'label': 'Teknologi', 'value': 'technology'},
  ];

  // Controller pencarian
  final TextEditingController _searchController =
      TextEditingController();

  // Mengambil berita pertama kali
  @override
  void initState() {
    super.initState();

    _newsFuture = _newsService.fetchTopHeadlines(
      category: _selectedCategory,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _localFilterController.dispose();
    super.dispose();
  }

  // Memilih kategori berita
  void _selectCategory(String category) {
    setState(() {
      _selectedCategory = category;

      // Mengosongkan pencarian ketika kategori dipilih
      _searchController.clear();

      _newsFuture = _newsService.fetchTopHeadlines(
        category: category,
      );
    });
  }

  // Mencari berita
  void _searchNews() {
    final query = _searchController.text.trim();

    if (query.isEmpty) {
      _selectCategory(_selectedCategory);
      return;
    }

    setState(() {
      _newsFuture = _newsService.searchArticles(
        query: query,
      );
    });
  }

  // Mengambil ulang berita
  void _retryFetch() {
    setState(() {
      _newsFuture = NewsService().fetchTopHeadlines(
        category: _selectedCategory,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('News App'),
        centerTitle: true,
      ),

      body: Column(
        children: [
          // Kolom pencarian berita
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _searchNews(),
              decoration: InputDecoration(
                hintText: 'Cari berita...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: _searchNews,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          // Daftar kategori berita
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              children: _categories.map((category) {
                final selected =
                    _selectedCategory == category['value'];

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(category['label']!),
                    selected: selected,
                    onSelected: (_) {
                      _selectCategory(category['value']!);
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          // Daftar berita
          Expanded(
            child: FutureBuilder<List<Article>>(
              future: _newsFuture,
              builder: (context, snapshot) {
                // Loading
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                // Error
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 48,
                          ),

                          const SizedBox(height: 12),

                          const Text('Gagal mengambil berita'),

                          const SizedBox(height: 8),

                          Text(
                            '${snapshot.error}',
                            textAlign: TextAlign.center,
                          ),

                          const SizedBox(height: 16),

                          // Tombol mencoba mengambil berita kembali
                          ElevatedButton(
                            onPressed: _retryFetch,
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // Data berita dengan filter lokal
                final List<Article> articles = filterByTitle(
                  snapshot.data ?? [],
                  _localKeyword,
                );

                // Jika berita kosong
                if (articles.isEmpty) {
                  return const Center(
                    child: Text('Tidak ada berita tersedia.'),
                  );
                }

                // Menampilkan daftar berita
                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: articles.length,
                  itemBuilder: (context, index) {
                    final article = articles[index];

                    return InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) {
                              return ArticleDetailPage(
                                article: article,
                              );
                            },
                          ),
                        );
                      },
                      child: Card(
                        margin: const EdgeInsets.only(
                          bottom: 12,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            // Gambar berita
                            if (article.imageUrl.isNotEmpty)
                              Image.network(
                                article.imageUrl,
                                width: double.infinity,
                                height: 200,
                                fit: BoxFit.cover,
                                errorBuilder:
                                    (context, error, stackTrace) {
                                  return const SizedBox(
                                    height: 120,
                                    child: Center(
                                      child: Icon(
                                        Icons.broken_image,
                                        size: 40,
                                      ),
                                    ),
                                  );
                                },
                              ),

                            // Informasi berita
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    article.sourceName,
                                    style: const TextStyle(
                                      color: Colors.blue,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  const SizedBox(height: 8),

                                  Text(
                                    article.title,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  const SizedBox(height: 8),

                                  Text(
                                    article.description.isEmpty
                                        ? 'Deskripsi tidak tersedia.'
                                        : article.description,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Filter berita berdasarkan judul
  List<Article> filterByTitle(
    List<Article> articles,
    String keyword,
  ) {
    if (keyword.trim().isEmpty) return articles;

    return articles.where((article) {
      return article.title
          .toLowerCase()
          .contains(keyword.trim().toLowerCase());
    }).toList();
  }
}
