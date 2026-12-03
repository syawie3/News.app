import 'package:flutter/material.dart';
import '../models/article.dart';
import '../services/news_service.dart';
import '../theme/app_theme.dart';
import '../widgets/news_cards.dart';
import '../widgets/news_footer.dart';
import '../widgets/news_header.dart';
import 'article_detail_page.dart';

class NewsPage extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final NewsService? newsService;

  const NewsPage({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
    this.newsService,
  });

  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  late final NewsService _newsService;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _localFilterController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  late Future<List<Article>> _newsFuture;
  String _selectedCategory = 'general';
  String _activeSearchQuery = '';
  String _localKeyword = '';
  bool _showingBookmarks = false;
  bool _isDemoMode = false;
  bool _showBackToTop = false;

  final List<Article> _bookmarks = [];
  List<Article> _latestLoadedArticles = [];

  @override
  void initState() {
    super.initState();
    _newsService = widget.newsService ?? NewsService();
    _newsFuture = _loadHeadlines('general');
    _scrollController.addListener(_onScroll);
    _searchController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  void _onScroll() {
    final shouldShow = _scrollController.hasClients &&
        _scrollController.offset > 420;
    if (shouldShow != _showBackToTop) {
      setState(() => _showBackToTop = shouldShow);
    }
  }

  Future<List<Article>> _loadHeadlines(String category) async {
    final items = await _newsService.fetchTopHeadlines(category: category);
    _latestLoadedArticles = items;
    return items;
  }

  Future<List<Article>> _loadSearch(String query) async {
    final items = await _newsService.searchArticles(query: query);
    _latestLoadedArticles = items;
    return items;
  }

  @override
  void dispose() {
    _searchController.dispose();
    _localFilterController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String get _currentCategoryLabel {
    if (_showingBookmarks) return 'Tersimpan';
    if (_activeSearchQuery.isNotEmpty) return 'Pencarian';
    return newsCategories
        .firstWhere(
          (c) => c.value == _selectedCategory,
          orElse: () => newsCategories.first,
        )
        .label;
  }

  void _selectCategory(String category) {
    setState(() {
      _showingBookmarks = false;
      _isDemoMode = false;
      _selectedCategory = category;
      _activeSearchQuery = '';
      _localKeyword = '';
      _searchController.clear();
      _localFilterController.clear();
      _newsFuture = _loadHeadlines(category);
    });
    _scrollToTop();
  }

  void _selectBookmarks() {
    setState(() {
      _showingBookmarks = true;
    });
    _scrollToTop();
  }

  void _searchNews() {
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      _selectCategory(_selectedCategory);
      return;
    }

    setState(() {
      _showingBookmarks = false;
      _isDemoMode = false;
      _activeSearchQuery = query;
      _localKeyword = '';
      _localFilterController.clear();
      _newsFuture = _loadSearch(query);
    });
  }

  void _clearSearch() {
    _searchController.clear();
    if (_activeSearchQuery.isNotEmpty) {
      _selectCategory(_selectedCategory);
    }
  }

  void _retryFetch() {
    setState(() {
      _isDemoMode = false;
      if (_activeSearchQuery.isNotEmpty) {
        _newsFuture = _loadSearch(_activeSearchQuery);
      } else {
        _newsFuture = _loadHeadlines(_selectedCategory);
      }
    });
  }

  void _activateDemoMode() {
    final samples = _newsService.getSampleArticles(category: _selectedCategory);
    setState(() {
      _isDemoMode = true;
      _showingBookmarks = false;
      _latestLoadedArticles = samples;
      _newsFuture = Future.value(samples);
    });
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
    );
  }

  bool _isBookmarked(Article article) {
    return _bookmarks.any(
      (b) => b.url == article.url && b.title == article.title,
    );
  }

  void _toggleBookmark(Article article) {
    final exists = _isBookmarked(article);
    setState(() {
      if (exists) {
        _bookmarks.removeWhere(
          (b) => b.url == article.url && b.title == article.title,
        );
      } else {
        _bookmarks.insert(0, article);
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          exists
              ? 'Berita dihapus dari daftar tersimpan.'
              : 'Berita disimpan ke daftar bacaan.',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _openArticle(Article article, List<Article> allArticles) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ArticleDetailPage(
          article: article,
          categoryLabel: _currentCategoryLabel,
          relatedArticles: allArticles,
          isBookmarked: _isBookmarked,
          onToggleBookmark: _toggleBookmark,
        ),
      ),
    );
  }

  List<Article> filterByTitle(List<Article> articles, String keyword) {
    if (keyword.trim().isEmpty) return articles;
    final lower = keyword.trim().toLowerCase();
    return articles.where((article) {
      return article.title.toLowerCase().contains(lower) ||
          article.sourceName.toLowerCase().contains(lower);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 640;

    return Scaffold(
      floatingActionButton: _showBackToTop
          ? FloatingActionButton.small(
              onPressed: _scrollToTop,
              backgroundColor: AppColors.editorialRed,
              foregroundColor: Colors.white,
              tooltip: 'Kembali ke atas',
              child: const Icon(Icons.arrow_upward),
            )
          : null,
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          children: [
            // Header Website Berita
            NewsWebsiteHeader(
              selectedCategory: _selectedCategory,
              showingBookmarks: _showingBookmarks,
              bookmarkCount: _bookmarks.length,
              isDarkMode: widget.isDarkMode,
              searchController: _searchController,
              activeSearchQuery: _activeSearchQuery,
              onSelectCategory: _selectCategory,
              onSelectBookmarks: _selectBookmarks,
              onSearch: _searchNews,
              onClearSearch: _clearSearch,
              onToggleTheme: widget.onToggleTheme,
              onRefresh: _retryFetch,
              tickerArticles: _latestLoadedArticles.take(5).toList(),
              onOpenArticle: (article) =>
                  _openArticle(article, _latestLoadedArticles),
            ),

            // Demo Mode Info Banner (only shown if user enabled demo fallback)
            if (_isDemoMode) _buildDemoBanner(),

            // Konten Utama Website
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1280),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 14 : 20,
                    vertical: isMobile ? 18 : 28,
                  ),
                  child: _showingBookmarks
                      ? _buildBookmarksContent()
                      : FutureBuilder<List<Article>>(
                          future: _newsFuture,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const NewsSkeletonView();
                            }

                            if (snapshot.hasError) {
                              return _buildErrorState(snapshot.error);
                            }

                            final rawArticles = snapshot.data ?? [];
                            final filtered =
                                filterByTitle(rawArticles, _localKeyword);

                            return _buildPortalFeed(
                              articles: filtered,
                              totalBeforeFilter: rawArticles.length,
                            );
                          },
                        ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Footer Website
            NewsWebsiteFooter(
              onSelectCategory: _selectCategory,
              onScrollToTop: _scrollToTop,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDemoBanner() {
    return Container(
      width: double.infinity,
      color: const Color(0xFFFEF3C7),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline,
                size: 18,
                color: Color(0xFF92400E),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Sedang menampilkan Berita Contoh (Mode Demo). Klik "Coba Live API" untuk memuat ulang dari NewsAPI.',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF92400E),
                  ),
                ),
              ),
              TextButton(
                onPressed: _retryFetch,
                child: const Text(
                  'Coba Live API',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF92400E),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionToolbar({
    required String title,
    required int count,
    bool showQuickFilter = true,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isDesktop = screenWidth >= 760;

    final heading = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 4,
          height: 24,
          decoration: BoxDecoration(
            color: AppColors.editorialRed,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.3,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : const Color(0xFFE2E8F0),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '$count berita',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white70 : AppColors.slate700,
            ),
          ),
        ),
      ],
    );

    final quickFilter = showQuickFilter
        ? SizedBox(
            width: isDesktop ? 260 : double.infinity,
            height: 38,
            child: TextField(
              controller: _localFilterController,
              onChanged: (val) => setState(() => _localKeyword = val),
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Saring judul di halaman ini...',
                hintStyle: TextStyle(
                  fontSize: 12.5,
                  color: isDark ? Colors.white54 : AppColors.slate500,
                ),
                prefixIcon: const Icon(Icons.filter_list, size: 17),
                suffixIcon: _localKeyword.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close, size: 16),
                        onPressed: () {
                          _localFilterController.clear();
                          setState(() => _localKeyword = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: isDark ? AppColors.darkSurface : Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: isDark
                        ? AppColors.darkBorder
                        : AppColors.lightBorder,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: isDark
                        ? AppColors.darkBorder
                        : AppColors.lightBorder,
                  ),
                ),
              ),
            ),
          )
        : const SizedBox.shrink();

    if (isDesktop) {
      return Row(
        children: [
          Expanded(child: heading),
          if (showQuickFilter) quickFilter,
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        heading,
        if (showQuickFilter) ...[
          const SizedBox(height: 12),
          quickFilter,
        ],
      ],
    );
  }

  Widget _buildPortalFeed({
    required List<Article> articles,
    required int totalBeforeFilter,
  }) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isDesktop = screenWidth >= 960;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    final sectionTitle = _activeSearchQuery.isNotEmpty
        ? 'Hasil Pencarian: "$_activeSearchQuery"'
        : 'Berita $_currentCategoryLabel';

    if (articles.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionToolbar(
            title: sectionTitle,
            count: 0,
            showQuickFilter: totalBeforeFilter > 0,
          ),
          const SizedBox(height: 32),
          _buildEmptyState(
            icon: Icons.article_outlined,
            title: _localKeyword.isNotEmpty
                ? 'Tidak ada berita yang cocok dengan saringan "$_localKeyword".'
                : 'Belum ada berita tersedia untuk kategori ini.',
            actionLabel: _localKeyword.isNotEmpty
                ? 'Hapus Saringan'
                : 'Kembali ke Utama',
            onAction: () {
              if (_localKeyword.isNotEmpty) {
                _localFilterController.clear();
                setState(() => _localKeyword = '');
              } else {
                _selectCategory('general');
              }
            },
          ),
        ],
      );
    }

    final heroArticle = articles.first;
    final sidebarArticles = articles.skip(1).take(4).toList();
    final gridArticles =
        articles.length > 5 ? articles.skip(5).toList() : <Article>[];

    final crossAxisCount = screenWidth >= 1040
        ? 3
        : screenWidth >= 640
            ? 2
            : 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionToolbar(
          title: sectionTitle,
          count: articles.length,
        ),
        const SizedBox(height: 20),

        // Bagian 1: Hero + Sidebar Berita Populer
        if (isDesktop && sidebarArticles.isNotEmpty)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 8,
                child: HeroNewsCard(
                  article: heroArticle,
                  categoryLabel: _currentCategoryLabel,
                  isBookmarked: _isBookmarked(heroArticle),
                  onTap: () => _openArticle(heroArticle, articles),
                  onToggleBookmark: () => _toggleBookmark(heroArticle),
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                flex: 4,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.local_fire_department,
                            size: 18,
                            color: AppColors.editorialRed,
                          ),
                          SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'BERITA TERPOPULER',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 18),
                      ...List.generate(sidebarArticles.length, (i) {
                        final item = sidebarArticles[i];
                        return Column(
                          children: [
                            CompactSideNewsCard(
                              rank: i + 1,
                              article: item,
                              onTap: () => _openArticle(item, articles),
                            ),
                            if (i < sidebarArticles.length - 1)
                              const Divider(height: 4),
                          ],
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          )
        else ...[
          HeroNewsCard(
            article: heroArticle,
            categoryLabel: _currentCategoryLabel,
            isBookmarked: _isBookmarked(heroArticle),
            onTap: () => _openArticle(heroArticle, articles),
            onToggleBookmark: () => _toggleBookmark(heroArticle),
          ),
          if (sidebarArticles.isNotEmpty) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.local_fire_department,
                        size: 18,
                        color: AppColors.editorialRed,
                      ),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'SOROTAN LAINNYA',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 16),
                  ...List.generate(sidebarArticles.length, (i) {
                    final item = sidebarArticles[i];
                    return Column(
                      children: [
                        CompactSideNewsCard(
                          rank: i + 1,
                          article: item,
                          onTap: () => _openArticle(item, articles),
                        ),
                        if (i < sidebarArticles.length - 1)
                          const Divider(height: 4),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ],
        ],

        // Bagian 2: Grid Berita Terbaru
        if (gridArticles.isNotEmpty) ...[
          const SizedBox(height: 34),
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: AppColors.editorialRed,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Kabar Terbaru Lainnya',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: gridArticles.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              mainAxisExtent: 410,
            ),
            itemBuilder: (context, index) {
              final item = gridArticles[index];
              return GridNewsCard(
                article: item,
                isBookmarked: _isBookmarked(item),
                onTap: () => _openArticle(item, articles),
                onToggleBookmark: () => _toggleBookmark(item),
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _buildBookmarksContent() {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final crossAxisCount = screenWidth >= 1040
        ? 3
        : screenWidth >= 640
            ? 2
            : 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionToolbar(
          title: 'Berita Tersimpan',
          count: _bookmarks.length,
          showQuickFilter: false,
        ),
        const SizedBox(height: 20),
        if (_bookmarks.isEmpty)
          _buildEmptyState(
            icon: Icons.bookmark_border,
            title:
                'Belum ada berita yang Anda simpan. Klik ikon bookmark pada kartu berita untuk menyimpannya di sini.',
            actionLabel: 'Jelajahi Berita Utama',
            onAction: () => _selectCategory('general'),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _bookmarks.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              mainAxisExtent: 410,
            ),
            itemBuilder: (context, index) {
              final item = _bookmarks[index];
              return GridNewsCard(
                article: item,
                isBookmarked: true,
                onTap: () => _openArticle(item, _bookmarks),
                onToggleBookmark: () => _toggleBookmark(item),
              );
            },
          ),
      ],
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 52,
            color: isDark ? Colors.white38 : AppColors.slate500,
          ),
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, height: 1.5),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: onAction,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.editorialRed,
              foregroundColor: Colors.white,
            ),
            child: Text(actionLabel),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(Object? error) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cleanMsg = error.toString().replaceFirst('Exception: ', '');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.editorialRed.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.wifi_off_rounded,
              size: 40,
              color: AppColors.editorialRed,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Gagal Memuat Berita',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Text(
              cleanMsg,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: isDark ? Colors.white70 : AppColors.slate700,
              ),
            ),
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: _retryFetch,
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Coba Lagi'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.editorialRed,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: _activateDemoMode,
                icon: const Icon(Icons.newspaper, size: 18),
                label: const Text('Lihat Berita Contoh (Mode Demo)'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
