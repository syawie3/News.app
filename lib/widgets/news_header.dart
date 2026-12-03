import 'dart:async';
import 'package:flutter/material.dart';
import '../models/article.dart';
import '../theme/app_theme.dart';

class NewsCategory {
  final String label;
  final String value;
  final IconData icon;

  const NewsCategory({
    required this.label,
    required this.value,
    required this.icon,
  });
}

const List<NewsCategory> newsCategories = [
  NewsCategory(label: 'Utama', value: 'general', icon: Icons.public),
  NewsCategory(label: 'Bisnis', value: 'business', icon: Icons.trending_up),
  NewsCategory(label: 'Teknologi', value: 'technology', icon: Icons.memory),
  NewsCategory(label: 'Sains', value: 'science', icon: Icons.science_outlined),
  NewsCategory(label: 'Olahraga', value: 'sports', icon: Icons.sports_soccer),
  NewsCategory(label: 'Hiburan', value: 'entertainment', icon: Icons.movie_outlined),
  NewsCategory(label: 'Kesehatan', value: 'health', icon: Icons.favorite_border),
];

class NewsWebsiteHeader extends StatelessWidget {
  final String selectedCategory;
  final bool showingBookmarks;
  final int bookmarkCount;
  final bool isDarkMode;
  final TextEditingController searchController;
  final String activeSearchQuery;
  final ValueChanged<String> onSelectCategory;
  final VoidCallback onSelectBookmarks;
  final VoidCallback onSearch;
  final VoidCallback onClearSearch;
  final VoidCallback onToggleTheme;
  final VoidCallback onRefresh;
  final List<Article> tickerArticles;
  final ValueChanged<Article> onOpenArticle;

  const NewsWebsiteHeader({
    super.key,
    required this.selectedCategory,
    required this.showingBookmarks,
    required this.bookmarkCount,
    required this.isDarkMode,
    required this.searchController,
    required this.activeSearchQuery,
    required this.onSelectCategory,
    required this.onSelectBookmarks,
    required this.onSearch,
    required this.onClearSearch,
    required this.onToggleTheme,
    required this.onRefresh,
    required this.tickerArticles,
    required this.onOpenArticle,
  });

  String _formattedToday() {
    final now = DateTime.now();
    const days = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]} ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final surfaceColor = isDark ? AppColors.darkSurface : Colors.white;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isDesktop = screenWidth >= 840;

    return Column(
      children: [
        // 1. Top Utility Strip
        Container(
          width: double.infinity,
          color: isDark ? const Color(0xFF070B14) : AppColors.navyDark,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1280),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 13,
                    color: Colors.white70,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      _formattedToday(),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (screenWidth >= 560) ...[
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'EDISI TERKINI',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  _UtilityIconButton(
                    icon: Icons.refresh,
                    tooltip: 'Muat Ulang Berita',
                    label: screenWidth >= 640 ? 'Perbarui' : null,
                    onTap: onRefresh,
                  ),
                  const SizedBox(width: 8),
                  _UtilityIconButton(
                    icon: isDarkMode
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                    tooltip: isDarkMode ? 'Mode Terang' : 'Mode Gelap',
                    label: screenWidth >= 640
                        ? (isDarkMode ? 'Terang' : 'Gelap')
                        : null,
                    onTap: onToggleTheme,
                  ),
                ],
              ),
            ),
          ),
        ),

        // 2. Editorial Masthead + Search Bar
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: surfaceColor,
            border: Border(bottom: BorderSide(color: borderColor)),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: 16,
            vertical: isDesktop ? 18 : 14,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1280),
              child: isDesktop
                  ? Row(
                      children: [
                        _MastheadLogo(
                          onTap: () => onSelectCategory('general'),
                        ),
                        const Spacer(),
                        SizedBox(
                          width: 400,
                          child: _HeaderSearchField(
                            controller: searchController,
                            hasQuery: activeSearchQuery.isNotEmpty ||
                                searchController.text.isNotEmpty,
                            onSearch: onSearch,
                            onClear: onClearSearch,
                          ),
                        ),
                        const SizedBox(width: 12),
                        _SavedArticlesButton(
                          count: bookmarkCount,
                          isActive: showingBookmarks,
                          onTap: onSelectBookmarks,
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _MastheadLogo(
                                compact: true,
                                onTap: () => onSelectCategory('general'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            _SavedArticlesButton(
                              count: bookmarkCount,
                              isActive: showingBookmarks,
                              onTap: onSelectBookmarks,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _HeaderSearchField(
                          controller: searchController,
                          hasQuery: activeSearchQuery.isNotEmpty ||
                              searchController.text.isNotEmpty,
                          onSearch: onSearch,
                          onClear: onClearSearch,
                        ),
                      ],
                    ),
            ),
          ),
        ),

        // 3. Horizontal Category Navigation Bar
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: surfaceColor,
            border: Border(bottom: BorderSide(color: borderColor)),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1280),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    ...newsCategories.map((cat) {
                      final isSelected = !showingBookmarks &&
                          activeSearchQuery.isEmpty &&
                          selectedCategory == cat.value;
                      return _CategoryNavItem(
                        label: cat.label,
                        isSelected: isSelected,
                        onTap: () => onSelectCategory(cat.value),
                      );
                    }),
                    _CategoryNavItem(
                      label: bookmarkCount > 0
                          ? 'Tersimpan ($bookmarkCount)'
                          : 'Tersimpan',
                      isSelected: showingBookmarks,
                      onTap: onSelectBookmarks,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // 4. Breaking News Ticker Bar
        if (tickerArticles.isNotEmpty)
          _BreakingNewsTicker(
            articles: tickerArticles,
            onOpenArticle: onOpenArticle,
          ),
      ],
    );
  }
}

class _MastheadLogo extends StatelessWidget {
  final VoidCallback onTap;
  final bool compact;

  const _MastheadLogo({required this.onTap, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: compact ? 34 : 42,
              height: compact ? 34 : 42,
              decoration: BoxDecoration(
                color: AppColors.editorialRed,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  'N',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: compact ? 20 : 24,
                    fontWeight: FontWeight.w900,
                    fontFamily: 'Georgia',
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  RichText(
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: compact ? 21 : 27,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.6,
                        color: isDark ? Colors.white : AppColors.navyDark,
                      ),
                      children: const [
                        TextSpan(text: 'NEWS'),
                        TextSpan(
                          text: '.APP',
                          style: TextStyle(color: AppColors.editorialRed),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    'PORTAL BERITA TERKINI',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: compact ? 9 : 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                      color: isDark ? Colors.white60 : AppColors.slate500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderSearchField extends StatelessWidget {
  final TextEditingController controller;
  final bool hasQuery;
  final VoidCallback onSearch;
  final VoidCallback onClear;

  const _HeaderSearchField({
    required this.controller,
    required this.hasQuery,
    required this.onSearch,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fillColor =
        isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9);

    return SizedBox(
      height: 44,
      child: TextField(
        controller: controller,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => onSearch(),
        style: const TextStyle(fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Cari berita, topik, atau peristiwa...',
          hintStyle: TextStyle(
            fontSize: 13.5,
            color: isDark ? Colors.white54 : AppColors.slate500,
          ),
          filled: true,
          fillColor: fillColor,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14),
          prefixIcon: const Icon(Icons.search, size: 20),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasQuery)
                IconButton(
                  tooltip: 'Hapus pencarian',
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: onClear,
                ),
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: FilledButton(
                  onPressed: onSearch,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.editorialRed,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 34),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Cari',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(
              color: AppColors.editorialRed,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}

class _SavedArticlesButton extends StatelessWidget {
  final int count;
  final bool isActive;
  final VoidCallback onTap;

  const _SavedArticlesButton({
    required this.count,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(
        isActive ? Icons.bookmark : Icons.bookmark_border,
        size: 18,
        color: isActive
            ? AppColors.editorialRed
            : (isDark ? Colors.white70 : AppColors.navyDark),
      ),
      label: Text(
        count > 0 ? 'Tersimpan ($count)' : 'Tersimpan',
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: isActive
              ? AppColors.editorialRed
              : (isDark ? Colors.white : AppColors.navyDark),
        ),
      ),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        side: BorderSide(
          color: isActive
              ? AppColors.editorialRed
              : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}

class _CategoryNavItem extends StatefulWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryNavItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_CategoryNavItem> createState() => _CategoryNavItemState();
}

class _CategoryNavItemState extends State<_CategoryNavItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor =
        isDark ? AppColors.editorialRedDark : AppColors.editorialRed;
    final defaultColor = isDark ? Colors.white70 : AppColors.slate700;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: widget.isSelected
                    ? activeColor
                    : (_hovered
                        ? activeColor.withValues(alpha: 0.4)
                        : Colors.transparent),
                width: 3,
              ),
            ),
          ),
          child: Text(
            widget.label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: widget.isSelected ? FontWeight.w800 : FontWeight.w600,
              color: widget.isSelected || _hovered ? activeColor : defaultColor,
            ),
          ),
        ),
      ),
    );
  }
}

class _UtilityIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final String? label;
  final VoidCallback onTap;

  const _UtilityIconButton({
    required this.icon,
    required this.tooltip,
    this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: Colors.white70),
              if (label != null) ...[
                const SizedBox(width: 5),
                Text(
                  label!,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BreakingNewsTicker extends StatefulWidget {
  final List<Article> articles;
  final ValueChanged<Article> onOpenArticle;

  const _BreakingNewsTicker({
    required this.articles,
    required this.onOpenArticle,
  });

  @override
  State<_BreakingNewsTicker> createState() => _BreakingNewsTickerState();
}

class _BreakingNewsTickerState extends State<_BreakingNewsTicker> {
  int _index = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void didUpdateWidget(covariant _BreakingNewsTicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.articles != widget.articles) {
      _index = 0;
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (!mounted || widget.articles.isEmpty) return;
      setState(() {
        _index = (_index + 1) % widget.articles.length;
      });
    });
  }

  void _next() {
    if (widget.articles.isEmpty) return;
    setState(() {
      _index = (_index + 1) % widget.articles.length;
    });
    _startTimer();
  }

  void _prev() {
    if (widget.articles.isEmpty) return;
    setState(() {
      _index = (_index - 1 + widget.articles.length) % widget.articles.length;
    });
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final current = widget.articles[_index % widget.articles.length];

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161F33) : const Color(0xFFFDF2F4),
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.darkBorder : const Color(0xFFF3D4DA),
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.editorialRed,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.bolt, size: 13, color: Colors.white),
                    SizedBox(width: 3),
                    Text(
                      'TERKINI',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => widget.onOpenArticle(current),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Align(
                        key: ValueKey(current.title),
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${current.sourceName}: ${current.title}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : AppColors.navyDark,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: _prev,
                icon: const Icon(Icons.chevron_left, size: 18),
                visualDensity: VisualDensity.compact,
                tooltip: 'Berita sebelumnya',
              ),
              IconButton(
                onPressed: _next,
                icon: const Icon(Icons.chevron_right, size: 18),
                visualDensity: VisualDensity.compact,
                tooltip: 'Berita berikutnya',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
