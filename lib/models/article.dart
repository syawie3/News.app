class Article {
  final String title;
  final String description;
  final String content;
  final String author;
  final String imageUrl;
  final String sourceName;
  final String publishedAt;
  final String url;

  const Article({
    required this.title,
    required this.description,
    this.content = '',
    this.author = '',
    required this.imageUrl,
    required this.sourceName,
    required this.publishedAt,
    required this.url,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    final source = json['source'] as Map<String, dynamic>?;
    return Article(
      title: (json['title'] as String?)?.trim().isNotEmpty == true
          ? (json['title'] as String).trim()
          : 'Judul tidak tersedia',
      description: (json['description'] as String?)?.trim() ?? '',
      content: (json['content'] as String?)?.trim() ?? '',
      author: (json['author'] as String?)?.trim() ?? '',
      imageUrl: (json['urlToImage'] as String?)?.trim() ?? '',
      sourceName: (source?['name'] as String?)?.trim().isNotEmpty == true
          ? (source!['name'] as String).trim()
          : 'Redaksi',
      publishedAt: (json['publishedAt'] as String?)?.trim() ?? '',
      url: (json['url'] as String?)?.trim() ?? '',
    );
  }

  bool get isValid =>
      title.isNotEmpty &&
      title != '[Removed]' &&
      url.isNotEmpty &&
      !url.contains('removed.com');

  DateTime? get publishedDateTime => DateTime.tryParse(publishedAt)?.toLocal();

  String get relativeTime {
    final dt = publishedDateTime;
    if (dt == null) return 'Baru saja';

    final diff = DateTime.now().difference(dt);
    if (diff.isNegative) return 'Baru saja';
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    if (diff.inDays < 7) return '${diff.inDays} hari lalu';
    return formattedDate;
  }

  String get formattedDate {
    final dt = publishedDateTime;
    if (dt == null) return '';

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final month = months[dt.month - 1];
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} $month ${dt.year}, $hour:$minute WIB';
  }

  String get cleanContent {
    if (content.isEmpty) return '';
    return content.replaceAll(RegExp(r'\s*\[\+\d+\s*chars\]$'), '').trim();
  }

  int get estimatedReadMinutes {
    final text = '$title $description $cleanContent';
    final wordCount =
        text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    final minutes = (wordCount / 180).ceil();
    return minutes < 1 ? 1 : minutes;
  }

  String get displayAuthor {
    if (author.isEmpty || author.startsWith('http')) return sourceName;
    return author;
  }
}
