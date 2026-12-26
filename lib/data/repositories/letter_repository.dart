import 'dart:convert';

import '../database_helper.dart';
import '../models/draft_letter.dart';

/// Persistencia de borradores de cartas en `nicaconsumo_user.db`.
class LetterRepository {
  LetterRepository(this._helper);

  final DatabaseHelper _helper;

  Future<List<DraftLetter>> getAllDrafts() async {
    final db = await _helper.userDb;
    final rows = await db.query('draft_letters', orderBy: 'updated_at DESC');
    return rows.map(DraftLetter.fromMap).toList(growable: false);
  }

  Future<int> insertDraft({
    required String templateId,
    required String title,
    required Map<String, dynamic> formData,
  }) async {
    final db = await _helper.userDb;
    final now = DateTime.now().toIso8601String();
    return db.insert('draft_letters', {
      'template_id': templateId,
      'title': title,
      'form_data': jsonEncode(formData),
      'created_at': now,
      'updated_at': now,
    });
  }

  Future<void> updateDraft({
    required int id,
    required String templateId,
    required String title,
    required Map<String, dynamic> formData,
  }) async {
    final db = await _helper.userDb;
    await db.update(
      'draft_letters',
      {
        'template_id': templateId,
        'title': title,
        'form_data': jsonEncode(formData),
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteDraft(int id) async {
    final db = await _helper.userDb;
    await db.delete('draft_letters', where: 'id = ?', whereArgs: [id]);
  }
}
