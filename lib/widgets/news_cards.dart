import 'package:flutter/material.dart';
import '../models/article.dart';
import '../theme/app_theme.dart';

class NewsImage extends StatelessWidget {
  final String imageUrl;
  final double? height;
  final double? width;
  final BorderRadius? borderRadius;
  final double scale;

  const NewsImage({
    super.key,
    required this.imageUrl,
    this.height,
    this.width,
    this.borderRadius,
    this.scale = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final placeholder = Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF1E293B), Color(0xFF0F172A)]
              : const [Color(0xFFE2E8F0), Color(0xFFCBD5E1)],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.newspaper_outlined,
          size: (height != null && height! < 90) ? 24 : 42,
          color: isDark ? Colors.white30 : Colors.black26,
        ),
      ),
    );

    Widget content;
    if (imageUrl.isEmpty) {
      content = placeholder;
    } else {
      content = AnimatedScale(
        scale: scale,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
        child: Image.network(
          imageUrl,
          height: height,
          width: width,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return placeholder;
          },
          errorBuilder: (context, error, stackTrace) => placeholder,
        ),
      );
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: content);
    }
    return ClipRect(child: content);
  }
}

class HeroNewsCard extends StatefulWidget {
  final Article article;
  final String categoryLabel;
  final bool isBookmarked;
  final VoidCallback onTap;
  final VoidCallback onToggleBookmark;

  const HeroNewsCard({
    super.key,
    required this.article,
    required this.categoryLabel,
    required this.isBookmarked,
    required this.onTap,
    required this.onToggleBookmark,
  });

  @override
  State<HeroNewsCard> createState() => _HeroNewsCardState();
}

class _HeroNewsCardState extends State<HeroNewsCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 640;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          height: isMobile ? 360 : 440,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _hovered
                  ? AppColors.editorialRed.withValues(alpha: 0.6)
                  : Colors.transparent,
              width: 1.5,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              NewsImage(
                imageUrl: widget.article.imageUrl,
                width: double.infinity,
                height: double.infinity,
                scale: _hovered ? 1.03 : 1.0,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.0, 0.38, 1.0],
                    colors: [
                      Colors.black.withValues(alpha: 0.12),
                      Colors.black.withValues(alpha: 0.35),
                      Colors.black.withValues(alpha: 0.88),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 16,
                left: 16,
                right: 16,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.editorialRed,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'SOROTAN ${widget.categoryLabel.toUpperCase()}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Material(
                      color: Colors.black.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(8),
                      child: IconButton(
                        tooltip: widget.isBookmarked
                            ? 'Hapus dari tersimpan'
                            : 'Simpan berita',
                        onPressed: widget.onToggleBookmark,
                        icon: Icon(
                          widget.isBookmarked
                              ? Icons.bookmark
                              : Icons.bookmark_border,
                          color: widget.isBookmarked
                              ? const Color(0xFFFBBF24)
                              : Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 22,
                right: 22,
                bottom: 22,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Wrap(
                      spacing: 10,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            widget.article.sourceName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          '${widget.article.relativeTime} • ${widget.article.estimatedReadMinutes} mnt baca',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      widget.article.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isMobile ? 21 : 28,
                        fontWeight: FontWeight.w800,
                        height: 1.22,
                        letterSpacing: -0.3,
                        decoration: _hovered ? TextDecoration.underline : null,
                        decorationColor: Colors.white,
                      ),
                    ),
                    if (widget.article.description.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        widget.article.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFE2E8F0),
                          fontSize: 14.5,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CompactSideNewsCard extends StatefulWidget {
  final int rank;
  final Article article;
  final VoidCallback onTap;

  const CompactSideNewsCard({
    super.key,
    required this.rank,
    required this.article,
    required this.onTap,
  });

  @override
  State<CompactSideNewsCard> createState() => _CompactSideNewsCardState();
}

class _CompactSideNewsCardState extends State<CompactSideNewsCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final rankStr = widget.rank.toString().padLeft(2, '0');

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 10),
          decoration: BoxDecoration(
            color: _hovered
                ? (isDark
                    ? Colors.white.withValues(alpha: 0.04)
                    : const Color(0xFFF8FAFC))
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                rankStr,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: _hovered
                      ? AppColors.editorialRed
                      : (isDark ? Colors.white24 : const Color(0xFFCBD5E1)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.article.sourceName.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                        color: isDark
                            ? AppColors.editorialRedDark
                            : AppColors.editorialRed,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.article.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                        color: _hovered
                            ? (isDark
                                ? AppColors.editorialRedDark
                                : AppColors.editorialRed)
                            : null,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      widget.article.relativeTime,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: isDark ? Colors.white54 : AppColors.slate500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              NewsImage(
                imageUrl: widget.article.imageUrl,
                width: 80,
                height: 64,
                borderRadius: BorderRadius.circular(8),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GridNewsCard extends StatefulWidget {
  final Article article;
  final bool isBookmarked;
  final VoidCallback onTap;
  final VoidCallback onToggleBookmark;

  const GridNewsCard({
    super.key,
    required this.article,
    required this.isBookmarked,
    required this.onTap,
    required this.onToggleBookmark,
  });

  @override
  State<GridNewsCard> createState() => _GridNewsCardState();
}

class _GridNewsCardState extends State<GridNewsCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = _hovered
        ? (isDark ? AppColors.editorialRedDark : AppColors.editorialRed)
            .withValues(alpha: 0.55)
        : (isDark ? AppColors.darkBorder : AppColors.lightBorder);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor, width: _hovered ? 1.4 : 1.0),
            boxShadow: _hovered
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.07),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: NewsImage(
                  imageUrl: widget.article.imageUrl,
                  width: double.infinity,
                  height: double.infinity,
                  scale: _hovered ? 1.04 : 1.0,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.editorialRed
                                    .withValues(alpha: isDark ? 0.18 : 0.09),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                widget.article.sourceName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? AppColors.editorialRedDark
                                      : AppColors.editorialRed,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            widget.article.relativeTime,
                            style: TextStyle(
                              fontSize: 11.5,
                              color:
                                  isDark ? Colors.white54 : AppColors.slate500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        widget.article.title,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          height: 1.32,
                          color: _hovered
                              ? (isDark
                                  ? AppColors.editorialRedDark
                                  : AppColors.editorialRed)
                              : null,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: Text(
                          widget.article.description.isEmpty
                              ? 'Klik untuk membaca ringkasan dan berita selengkapnya dari sumber resmi.'
                              : widget.article.description,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.5,
                            color:
                                isDark ? Colors.white70 : AppColors.slate700,
                          ),
                        ),
                      ),
                      const Divider(height: 18),
                      Row(
                        children: [
                          Icon(
                            Icons.schedule,
                            size: 14,
                            color:
                                isDark ? Colors.white54 : AppColors.slate500,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${widget.article.estimatedReadMinutes} mnt baca',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? Colors.white54
                                  : AppColors.slate500,
                            ),
                          ),
                          const Spacer(),
                          InkWell(
                            onTap: widget.onToggleBookmark,
                            borderRadius: BorderRadius.circular(6),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Icon(
                                widget.isBookmarked
                                    ? Icons.bookmark
                                    : Icons.bookmark_border,
                                size: 19,
                                color: widget.isBookmarked
                                    ? AppColors.editorialRed
                                    : (isDark
                                        ? Colors.white60
                                        : AppColors.slate500),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class NewsSkeletonView extends StatelessWidget {
  const NewsSkeletonView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final boxColor =
        isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isDesktop = screenWidth >= 960;
    final crossAxisCount = screenWidth >= 1024
        ? 3
        : screenWidth >= 640
            ? 2
            : 1;

    Widget skeletonBox(double height, {double? width, double radius = 10}) {
      return Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: boxColor,
          borderRadius: BorderRadius.circular(radius),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isDesktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 8, child: skeletonBox(420, radius: 14)),
              const SizedBox(width: 24),
              Expanded(
                flex: 4,
                child: Column(
                  children: List.generate(
                    4,
                    (i) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: skeletonBox(92, radius: 10),
                    ),
                  ),
                ),
              ),
            ],
          )
        else
          skeletonBox(300, radius: 14),
        const SizedBox(height: 28),
        skeletonBox(24, width: 200, radius: 6),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 6,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
            mainAxisExtent: 380,
          ),
          itemBuilder: (context, index) => skeletonBox(380, radius: 12),
        ),
      ],
    );
  }
}
