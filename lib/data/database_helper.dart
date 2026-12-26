import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../core/utils/text_normalizer.dart';
import 'seed_guides.dart';

/// Acceso a las dos bases SQLite locales de NicaConsumo.
///
/// * `nicaconsumo_static.db`: contenido de solo lectura (Ley N.º 842 + guías)
///   sembrado desde `assets/data/ley_842.json` y `seed_guides.dart`.
/// * `nicaconsumo_user.db`: datos personales (marcas de artículos y borradores).
///
/// Ninguna de las dos usa red ni almacenamiento externo.
class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static const String staticDbName = 'nicaconsumo_static.db';
  static const String userDbName = 'nicaconsumo_user.db';

  Database? _staticDb;
  Database? _userDb;

  /// Abre y prepara ambas bases de datos. Se llama una vez en `main()`.
  Future<void> init() async {
    await staticDb;
    await userDb;
  }

  Future<Database> get staticDb async => _staticDb ??= await _openStatic();
  Future<Database> get userDb async => _userDb ??= await _openUser();

  Future<Database> _openStatic() async {
    final dir = await getDatabasesPath();
    final path = p.join(dir, staticDbName);
    return openDatabase(
      path,
      version: 2,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _createStaticSchema(db);
        await _seedStatic(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('DROP TABLE IF EXISTS articles_fts');
          await db.execute('DROP TABLE IF EXISTS articles');
          await db.execute('DROP TABLE IF EXISTS chapters');
          await db.execute('DROP TABLE IF EXISTS titles');
          await db.execute('DROP TABLE IF EXISTS guides');
          await _createStaticSchema(db);
          await _seedStatic(db);
        }
      },
      onOpen: (db) async {
        // Autocuración: si el archivo existía pero quedó vacío, vuelve a sembrar.
        final count = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM articles')) ?? 0;
        if (count == 0) {
          await db.transaction((txn) async {
            await _seedStatic(txn);
          });
        }
      },
    );
  }

  Future<Database> _openUser() async {
    final dir = await getDatabasesPath();
    final path = p.join(dir, userDbName);
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await _createUserSchema(db);
      },
    );
  }

  Future<void> _createStaticSchema(Database db) async {
    await db.execute('''
      CREATE TABLE titles (
        id INTEGER PRIMARY KEY,
        number TEXT NOT NULL,
        name TEXT NOT NULL,
        sort_order INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE chapters (
        id INTEGER PRIMARY KEY,
        title_id INTEGER NOT NULL REFERENCES titles(id),
        number TEXT NOT NULL,
        name TEXT NOT NULL,
        sort_order INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE articles (
        id INTEGER PRIMARY KEY,
        chapter_id INTEGER NOT NULL REFERENCES chapters(id),
        number INTEGER NOT NULL UNIQUE,
        label TEXT NOT NULL,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        content_norm TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE VIRTUAL TABLE articles_fts USING fts4(
          content="articles",
          label,
          title,
          content_norm,
          tokenize=unicode61
      )
    ''');
    await db.execute('''
      CREATE TABLE guides (
        id TEXT PRIMARY KEY,
        topic TEXT NOT NULL,
        sort_order INTEGER NOT NULL,
        payload TEXT NOT NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_chapters_title ON chapters(title_id)');
    await db.execute('CREATE INDEX idx_articles_chapter ON articles(chapter_id)');
    await db.execute('CREATE INDEX idx_articles_number ON articles(number)');
  }

  Future<void> _seedStatic(DatabaseExecutor db) async {
    final rawJson = await rootBundle.loadString('assets/data/ley_842.json');
    final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
    final titles = (decoded['titulos'] as List<dynamic>).cast<Map<String, dynamic>>();
    final batch = db.batch();
    var chapterId = 0;

    for (var titleIndex = 0; titleIndex < titles.length; titleIndex++) {
      final title = titles[titleIndex];
      final titleId = titleIndex + 1;
      batch.insert('titles', {
        'id': titleId,
        'number': title['numero'] as String,
        'name': title['titulo'] as String,
        'sort_order': titleIndex,
      });
      final chapters = (title['capitulos'] as List<dynamic>).cast<Map<String, dynamic>>();
      for (var chapterIndex = 0; chapterIndex < chapters.length; chapterIndex++) {
        final chapter = chapters[chapterIndex];
        chapterId += 1;
        batch.insert('chapters', {
          'id': chapterId,
          'title_id': titleId,
          'number': chapter['numero'] as String,
          'name': chapter['titulo'] as String,
          'sort_order': chapterIndex,
        });
        final articles = (chapter['articulos'] as List<dynamic>).cast<Map<String, dynamic>>();
        for (final article in articles) {
          final number = article['numero'] as int;
          final label = article['etiqueta'] as String;
          final titleText = article['titulo'] as String;
          final content = article['contenido'] as String;
          final contentNorm = article['contenido_norm'] as String;
          batch.insert('articles', {
            'id': number,
            'chapter_id': chapterId,
            'number': number,
            'label': label,
            'title': titleText,
            'content': content,
            'content_norm': contentNorm,
          });
          batch.rawInsert(
            'INSERT INTO articles_fts(docid, label, title, content_norm) VALUES (?, ?, ?, ?)',
            [number, label, titleText, contentNorm],
          );
        }
      }
    }

    for (var index = 0; index < kSeedGuides.length; index++) {
      final guide = kSeedGuides[index];
      batch.insert('guides', {
        'id': guide.id,
        'topic': guide.topic,
        'sort_order': index,
        'payload': jsonEncode(guide.toJson()),
      });
    }
    await batch.commit(noResult: true);
  }

  Future<void> _createUserSchema(Database db) async {
    await db.execute('''
      CREATE TABLE article_marks (
        article_number INTEGER PRIMARY KEY,
        highlight_color TEXT,
        is_favorite INTEGER NOT NULL DEFAULT 0,
        note TEXT,
        updated_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE draft_letters (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        template_id TEXT NOT NULL,
        title TEXT NOT NULL,
        form_data TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_draft_updated ON draft_letters(updated_at DESC)');
  }

  /// Utilidad de depuración: verifica que FTS4 responda a una consulta simple.
  Future<bool> verifyFts() async {
    final db = await staticDb;
    final normalized = normalizeForFts('energia');
    final rows = await db.rawQuery(
      'SELECT docid FROM articles_fts WHERE articles_fts MATCH ? LIMIT 1',
      ['$normalized*'],
    );
    return rows.isNotEmpty;
  }
}
