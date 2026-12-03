import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'news_header.dart';

class NewsWebsiteFooter extends StatelessWidget {
  final ValueChanged<String> onSelectCategory;
  final VoidCallback onScrollToTop;

  const NewsWebsiteFooter({
    super.key,
    required this.onSelectCategory,
    required this.onScrollToTop,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isDesktop = screenWidth >= 840;

    return Container(
      width: double.infinity,
      color: AppColors.navyDark,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isDesktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 4, child: _BrandColumn()),
                    const SizedBox(width: 40),
                    Expanded(
                      flex: 5,
                      child: _CategoryLinksColumn(
                        onSelectCategory: onSelectCategory,
                      ),
                    ),
                    const SizedBox(width: 40),
                    Expanded(
                      flex: 3,
                      child: _InfoColumn(onScrollToTop: onScrollToTop),
                    ),
                  ],
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _BrandColumn(),
                    const SizedBox(height: 28),
                    _CategoryLinksColumn(onSelectCategory: onSelectCategory),
                    const SizedBox(height: 28),
                    _InfoColumn(onScrollToTop: onScrollToTop),
                  ],
                ),
              const SizedBox(height: 32),
              const Divider(color: Color(0xFF1E293B)),
              const SizedBox(height: 18),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '© ${DateTime.now().year} NEWS.APP — Portal Berita Terkini. Didukung oleh NewsAPI.',
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BrandColumn extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: const TextSpan(
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
              color: Colors.white,
            ),
            children: [
              TextSpan(text: 'NEWS'),
              TextSpan(
                text: '.APP',
                style: TextStyle(color: AppColors.editorialRedDark),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Menyajikan berita utama, perkembangan teknologi, bisnis, sains, olahraga, dan informasi global secara cepat, rapi, dan mudah dibaca di berbagai perangkat.',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 13.5,
            height: 1.6,
          ),
        ),
      ],
    );
  }
}

class _CategoryLinksColumn extends StatelessWidget {
  final ValueChanged<String> onSelectCategory;

  const _CategoryLinksColumn({required this.onSelectCategory});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'KANAL BERITA',
          style: TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 18,
          runSpacing: 10,
          children: newsCategories.map((cat) {
            return MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => onSelectCategory(cat.value),
                child: Text(
                  cat.label,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _InfoColumn extends StatelessWidget {
  final VoidCallback onScrollToTop;

  const _InfoColumn({required this.onScrollToTop});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'NAVIGASI',
          style: TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: onScrollToTop,
          icon: const Icon(Icons.arrow_upward, size: 16, color: Colors.white),
          label: const Text(
            'Kembali ke Atas',
            style: TextStyle(color: Colors.white, fontSize: 13),
          ),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Color(0xFF334155)),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          ),
        ),
      ],
    );
  }
}
