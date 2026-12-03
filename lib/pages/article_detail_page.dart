import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/article.dart';
import '../theme/app_theme.dart';
import '../widgets/news_cards.dart';

class ArticleDetailPage extends StatefulWidget {
  final Article article;
  final String categoryLabel;
  final List<Article> relatedArticles;
  final bool Function(Article) isBookmarked;
  final ValueChanged<Article> onToggleBookmark;

  const ArticleDetailPage({
    super.key,
    required this.article,
    this.categoryLabel = 'Berita',
    this.relatedArticles = const [],
    required this.isBookmarked,
    required this.onToggleBookmark,
  });

  @override
  State<ArticleDetailPage> createState() => _ArticleDetailPageState();
}

class _ArticleDetailPageState extends State<ArticleDetailPage> {
  Future<void> _openOriginalArticle() async {
    final uri = Uri.tryParse(widget.article.url);
    if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tautan artikel asli tidak valid.')),
      );
      return;
    }

    final launched = await launchUrl(
      uri,
      mode: LaunchMode.platformDefault,
      webOnlyWindowName: '_blank',
    );

    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membuka artikel asli.')),
      );
    }
  }

  Future<void> _copyLink() async {
    if (widget.article.url.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: widget.article.url));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Tautan berita disalin ke clipboard.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _openRelated(Article target) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ArticleDetailPage(
          article: target,
          categoryLabel: widget.categoryLabel,
          relatedArticles: [
            widget.article,
            ...widget.relatedArticles.where((a) => a.url != target.url),
          ],
          isBookmarked: widget.isBookmarked,
          onToggleBookmark: widget.onToggleBookmark,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 640;
    final saved = widget.isBookmarked(widget.article);

    final related = widget.relatedArticles
        .where((a) => a.url != widget.article.url && a.title != widget.article.title)
        .take(3)
        .toList();

    return Scaffold(
      body: Column(
        children: [
          // Top editorial navigation bar
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : Colors.white,
              border: Border(bottom: BorderSide(color: borderColor)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: Row(
                  children: [
                    TextButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, size: 18),
                      label: Text(isMobile ? 'Kembali' : 'Kembali ke Beranda'),
                      style: TextButton.styleFrom(
                        foregroundColor:
                            isDark ? Colors.white : AppColors.navyDark,
                      ),
                    ),
                    const Spacer(),
                    if (!isMobile)
                      RichText(
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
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
                    const Spacer(),
                    IconButton(
                      tooltip: 'Salin tautan',
                      onPressed: _copyLink,
                      icon: const Icon(Icons.link, size: 20),
                    ),
                    IconButton(
                      tooltip:
                          saved ? 'Hapus dari tersimpan' : 'Simpan berita',
                      onPressed: () {
                        setState(() {
                          widget.onToggleBookmark(widget.article);
                        });
                      },
                      icon: Icon(
                        saved ? Icons.bookmark : Icons.bookmark_border,
                        color: saved ? AppColors.editorialRed : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Main Article Content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 16 : 24,
                vertical: isMobile ? 20 : 32,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 840),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Breadcrumb
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'Beranda',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: isDark
                                  ? Colors.white54
                                  : AppColors.slate500,
                            ),
                          ),
                          Icon(
                            Icons.chevron_right,
                            size: 15,
                            color: isDark ? Colors.white38 : AppColors.slate500,
                          ),
                          Text(
                            widget.categoryLabel,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? AppColors.editorialRedDark
                                  : AppColors.editorialRed,
                            ),
                          ),
                          Icon(
                            Icons.chevron_right,
                            size: 15,
                            color: isDark ? Colors.white38 : AppColors.slate500,
                          ),
                          Text(
                            widget.article.sourceName,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: isDark
                                  ? Colors.white70
                                  : AppColors.slate700,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Source badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.editorialRed,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          widget.article.sourceName.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.7,
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Headline
                      Text(
                        widget.article.title,
                        style: TextStyle(
                          fontSize: isMobile ? 25 : 34,
                          fontWeight: FontWeight.w900,
                          height: 1.24,
                          letterSpacing: -0.5,
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Author & Metadata row
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkSurface : Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: borderColor),
                        ),
                        child: Wrap(
                          spacing: 16,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircleAvatar(
                                  radius: 15,
                                  backgroundColor: AppColors.editorialRed
                                      .withValues(alpha: 0.12),
                                  child: Text(
                                    widget.article.displayAuthor[0]
                                        .toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.editorialRed,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 9),
                                ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 260),
                                  child: Text(
                                    widget.article.displayAuthor,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (widget.article.formattedDate.isNotEmpty)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.calendar_today_outlined,
                                    size: 14,
                                    color: isDark
                                        ? Colors.white54
                                        : AppColors.slate500,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    widget.article.formattedDate,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: isDark
                                          ? Colors.white70
                                          : AppColors.slate500,
                                    ),
                                  ),
                                ],
                              ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.schedule,
                                  size: 14,
                                  color: isDark
                                      ? Colors.white54
                                      : AppColors.slate500,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  '${widget.article.estimatedReadMinutes} menit baca',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: isDark
                                        ? Colors.white70
                                        : AppColors.slate500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 22),

                      // Hero Image
                      AspectRatio(
                        aspectRatio: 16 / 9,
                        child: NewsImage(
                          imageUrl: widget.article.imageUrl,
                          width: double.infinity,
                          height: double.infinity,
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Ilustrasi / Foto: ${widget.article.sourceName}',
                        style: TextStyle(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          color: isDark ? Colors.white54 : AppColors.slate500,
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Article Content Card
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(isMobile ? 18 : 28),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkSurface : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: borderColor),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (widget.article.description.isNotEmpty) ...[
                              Text(
                                widget.article.description,
                                style: TextStyle(
                                  fontSize: isMobile ? 16.5 : 18,
                                  fontWeight: FontWeight.w600,
                                  height: 1.65,
                                ),
                              ),
                              if (widget.article.cleanContent.isNotEmpty &&
                                  widget.article.cleanContent !=
                                      widget.article.description)
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 18),
                                  child: Divider(),
                                ),
                            ],
                            if (widget.article.cleanContent.isNotEmpty &&
                                widget.article.cleanContent !=
                                    widget.article.description)
                              Text(
                                widget.article.cleanContent,
                                style: TextStyle(
                                  fontSize: 16.5,
                                  height: 1.8,
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.88)
                                      : AppColors.slate700,
                                ),
                              ),
                            if (widget.article.description.isEmpty &&
                                widget.article.cleanContent.isEmpty)
                              Text(
                                'Ringkasan artikel tidak tersedia dari sumber feed. Silakan buka artikel asli di bawah ini untuk membaca berita lengkap.',
                                style: TextStyle(
                                  fontSize: 16,
                                  height: 1.7,
                                  color: isDark
                                      ? Colors.white70
                                      : AppColors.slate700,
                                ),
                              ),
                            const SizedBox(height: 26),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF1A253D)
                                    : const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: borderColor),
                              ),
                              child: Wrap(
                                spacing: 16,
                                runSpacing: 12,
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Ingin membaca liputan penuh?',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        'Lanjutkan membaca langsung di situs ${widget.article.sourceName}.',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: isDark
                                              ? Colors.white70
                                              : AppColors.slate500,
                                        ),
                                      ),
                                    ],
                                  ),
                                  FilledButton.icon(
                                    onPressed: _openOriginalArticle,
                                    icon: const Icon(Icons.open_in_new, size: 18),
                                    label: const Text(
                                      'Baca Artikel Asli',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppColors.editorialRed,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 20,
                                        vertical: 14,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Related Stories
                      if (related.isNotEmpty) ...[
                        const SizedBox(height: 36),
                        Row(
                          children: [
                            Container(
                              width: 4,
                              height: 22,
                              decoration: BoxDecoration(
                                color: AppColors.editorialRed,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Text(
                              'Berita Lainnya',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final cols = constraints.maxWidth >= 700
                                ? 3
                                : constraints.maxWidth >= 460
                                    ? 2
                                    : 1;
                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: related.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: cols,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                                mainAxisExtent: 340,
                              ),
                              itemBuilder: (context, index) {
                                final item = related[index];
                                return GridNewsCard(
                                  article: item,
                                  isBookmarked: widget.isBookmarked(item),
                                  onTap: () => _openRelated(item),
                                  onToggleBookmark: () {
                                    setState(() {
                                      widget.onToggleBookmark(item);
                                    });
                                  },
                                );
                              },
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
