import 'dart:convert';

import '../../core/utils/text_normalizer.dart';
import '../database_helper.dart';
import '../models/guide.dart';

/// Acceso a las guías prácticas sembradas en la base estática.
class GuideRepository {
  GuideRepository(this._helper);

  final DatabaseHelper _helper;

  Future<List<Guide>> getAllGuides() async {
    final db = await _helper.staticDb;
    final rows = await db.query('guides', orderBy: 'sort_order ASC');
    final guides = <Guide>[];
    for (final row in rows) {
      try {
        final decoded = jsonDecode(row['payload'] as String) as Map<String, dynamic>;
        guides.add(Guide.fromJson(decoded));
      } catch (_) {
        // Una guía corrupta no debe impedir mostrar las demás.
      }
    }
    return guides;
  }

  /// Búsqueda por palabras clave en título, pasos, documentos y base legal.
  Future<List<Guide>> searchGuides(String rawQuery, {int limit = 6}) async {
    final tokens = queryTokens(rawQuery);
    if (tokens.isEmpty) return const [];
    final guides = await getAllGuides();
    final scored = <({Guide guide, int score, int order})>[];
    for (var index = 0; index < guides.length; index++) {
      final guide = guides[index];
      final haystack = _haystack(guide);
      if (!matchesAllTokens(haystack, tokens)) continue;
      var score = 0;
      for (final token in tokens) {
        score += _countOccurrences(haystack, token);
        if (normalizeForFts(guide.topic).contains(token)) score += 6;
        if (normalizeForFts(guide.claimTitle).contains(token)) score += 4;
      }
      scored.add((guide: guide, score: score, order: index));
    }
    scored.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      return byScore != 0 ? byScore : a.order.compareTo(b.order);
    });
    return scored.take(limit).map((entry) => entry.guide).toList(growable: false);
  }

  String _haystack(Guide guide) {
    final buffer = StringBuffer()
      ..writeln(guide.topic)
      ..writeln(guide.claimTitle)
      ..writeln(guide.summary)
      ..writeln(guide.intro);
    for (final step in guide.steps) {
      buffer.writeln(step.text);
    }
    for (final document in guide.documents) {
      buffer.writeln(document);
    }
    for (final entity in guide.whereToClaim) {
      buffer.writeln('${entity.name} ${entity.description}');
    }
    for (final tip in guide.tips) {
      buffer.writeln(tip);
    }
    for (final ref in guide.legalRefs) {
      buffer.writeln('articulo $ref');
    }
    return normalizeForFts(buffer.toString());
  }

  int _countOccurrences(String haystack, String token) {
    var count = 0;
    var from = 0;
    while (true) {
      final index = haystack.indexOf(token, from);
      if (index < 0) break;
      count += 1;
      from = index + token.length;
      if (count >= 12) break;
    }
    return count;
  }
}
