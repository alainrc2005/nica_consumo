import 'package:sqflite/sqflite.dart';

import '../../core/utils/text_normalizer.dart';
import '../database_helper.dart';
import '../models/law_models.dart';

/// Consultas de solo lectura sobre la Ley N.º 842 en `nicaconsumo_static.db`.
class LawRepository {
  LawRepository(this._helper);

  final DatabaseHelper _helper;

  static const String _articleSelect = '''
    SELECT a.id, a.number, a.label, a.title, a.content, a.content_norm,
           a.chapter_id,
           c.number AS chapter_number, c.name AS chapter_name,
           t.number AS title_number, t.name AS title_name
    FROM articles a
    JOIN chapters c ON c.id = a.chapter_id
    JOIN titles t ON t.id = c.title_id
  ''';

  Future<List<LawTitle>> getLawStructure() async {
    final db = await _helper.staticDb;
    final titleRows = await db.query('titles', orderBy: 'sort_order ASC');
    final chapterRows = await db.query('chapters', orderBy: 'title_id ASC, sort_order ASC');
    final articleRows = await db.query(
      'articles',
      columns: ['number', 'label', 'title', 'chapter_id'],
      orderBy: 'number ASC',
    );

    final summariesByChapter = <int, List<ArticleSummary>>{};
    for (final row in articleRows) {
      final chapterId = row['chapter_id'] as int;
      summariesByChapter.putIfAbsent(chapterId, () => []).add(
            ArticleSummary(
              number: row['number'] as int,
              label: row['label'] as String,
              title: row['title'] as String,
            ),
          );
    }

    final chaptersByTitle = <int, List<LawChapter>>{};
    for (final row in chapterRows) {
      final titleId = row['title_id'] as int;
      final id = row['id'] as int;
      chaptersByTitle.putIfAbsent(titleId, () => []).add(
            LawChapter(
              id: id,
              titleId: titleId,
              number: row['number'] as String,
              name: row['name'] as String,
              sortOrder: row['sort_order'] as int,
              articles: summariesByChapter[id] ?? const [],
            ),
          );
    }

    return titleRows.map((row) {
      final id = row['id'] as int;
      return LawTitle(
        id: id,
        number: row['number'] as String,
        name: row['name'] as String,
        sortOrder: row['sort_order'] as int,
        chapters: chaptersByTitle[id] ?? const [],
      );
    }).toList(growable: false);
  }

  Future<List<Article>> getAllArticles() async {
    final db = await _helper.staticDb;
    final rows = await db.rawQuery('$_articleSelect ORDER BY a.number ASC');
    return rows.map(Article.fromMap).toList(growable: false);
  }

  Future<Article?> getArticleByNumber(int number) async {
    final db = await _helper.staticDb;
    final rows = await db.rawQuery('$_articleSelect WHERE a.number = ? LIMIT 1', [number]);
    if (rows.isEmpty) return null;
    return Article.fromMap(rows.first);
  }

  Future<List<Article>> getArticlesByNumbers(Iterable<int> numbers) async {
    final unique = numbers.toSet().toList();
    if (unique.isEmpty) return const [];
    final db = await _helper.staticDb;
    final placeholders = List.filled(unique.length, '?').join(', ');
    final rows = await db.rawQuery(
      '$_articleSelect WHERE a.number IN ($placeholders) ORDER BY a.number ASC',
      unique,
    );
    return rows.map(Article.fromMap).toList(growable: false);
  }

  /// Búsqueda FTS4 con coincidencia por prefijo y sin distinción de tildes.
  ///
  /// Si la consulta es «art 84», «artículo 84» o similar, devuelve ese artículo.
  Future<List<Article>> searchArticles(String rawQuery, {int limit = 40}) async {
    final cleaned = rawQuery.trim();
    if (cleaned.isEmpty) return const [];

    final explicitNumber = explicitArticleNumber(cleaned);
    if (explicitNumber != null) {
      final article = await getArticleByNumber(explicitNumber);
      return article == null ? const [] : [article];
    }

    final matchQuery = buildFtsQuery(cleaned);
    if (matchQuery == null) return const [];

    final db = await _helper.staticDb;
    try {
      final rows = await db.rawQuery(
        '''
        SELECT a.id, a.number, a.label, a.title, a.content, a.content_norm,
               a.chapter_id,
               c.number AS chapter_number, c.name AS chapter_name,
               t.number AS title_number, t.name AS title_name
        FROM articles_fts
        JOIN articles a ON a.id = articles_fts.docid
        JOIN chapters c ON c.id = a.chapter_id
        JOIN titles t ON t.id = c.title_id
        WHERE articles_fts MATCH ?
        ORDER BY a.number ASC
        LIMIT ?
        ''',
        [matchQuery, limit],
      );
      return rows.map(Article.fromMap).toList(growable: false);
    } on DatabaseException {
      // Una consulta FTS malformada nunca debe tumbar la pantalla de búsqueda.
      return const [];
    }
  }
}
