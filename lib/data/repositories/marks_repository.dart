import 'package:sqflite/sqflite.dart';

import '../database_helper.dart';
import '../models/article_mark.dart';

/// Persistencia de favoritos, resaltados y notas en `nicaconsumo_user.db`.
class MarksRepository {
  MarksRepository(this._helper);

  final DatabaseHelper _helper;

  Future<List<ArticleMark>> getAllMarks() async {
    final db = await _helper.userDb;
    final rows = await db.query('article_marks', orderBy: 'updated_at DESC');
    return rows.map(ArticleMark.fromMap).toList(growable: false);
  }

  Future<void> upsertMark(ArticleMark mark) async {
    final db = await _helper.userDb;
    await db.insert(
      'article_marks',
      mark.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteMark(int articleNumber) async {
    final db = await _helper.userDb;
    await db.delete('article_marks', where: 'article_number = ?', whereArgs: [articleNumber]);
  }
}
