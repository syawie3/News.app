import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:news_app/main.dart';
import 'package:news_app/models/article.dart';
import 'package:news_app/services/news_service.dart';

class _FakeNewsService extends NewsService {
  @override
  Future<List<Article>> fetchTopHeadlines({String category = 'general'}) async {
    return getSampleArticles(category: category);
  }

  @override
  Future<List<Article>> searchArticles({required String query}) async {
    return getSampleArticles()
        .where((a) => a.title.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}

void main() {
  testWidgets('NewsApp renders portal masthead, categories, and articles',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(NewsApp(newsService: _FakeNewsService()));
    await tester.pumpAndSettle();

    // Categories appear in both header navigation and footer links
    expect(find.text('Utama'), findsAtLeastNWidgets(2));
    expect(find.text('Bisnis'), findsAtLeastNWidgets(2));
    expect(find.text('Teknologi'), findsAtLeastNWidgets(2));
    expect(find.text('Berita Utama'), findsOneWidget);
    expect(find.text('BERITA TERPOPULER'), findsOneWidget);
    expect(find.text('Kabar Terbaru Lainnya'), findsOneWidget);

    // Bookmark the hero article and open Tersimpan tab
    await tester.tap(find.byTooltip('Simpan berita').first);
    await tester.pumpAndSettle();

    expect(find.text('Tersimpan (1)'), findsAtLeastNWidgets(1));
  });

  testWidgets('NewsApp renders cleanly on mobile viewport',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(NewsApp(newsService: _FakeNewsService()));
    await tester.pumpAndSettle();

    expect(find.text('Berita Utama'), findsOneWidget);
    expect(find.text('SOROTAN LAINNYA'), findsOneWidget);
  });

  test('Article.fromJson filters removed articles and cleans content suffix',
      () {
    final removed = Article.fromJson({
      'title': '[Removed]',
      'url': 'https://removed.com',
    });
    expect(removed.isValid, isFalse);

    final valid = Article.fromJson({
      'title': 'Judul Berita',
      'description': 'Ringkasan',
      'content': 'Isi berita lengkap [+1234 chars]',
      'url': 'https://example.com/news',
      'source': {'name': 'Media'},
    });
    expect(valid.isValid, isTrue);
    expect(valid.cleanContent, 'Isi berita lengkap');
  });
}
