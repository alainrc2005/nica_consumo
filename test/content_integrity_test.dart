import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nica_consumo/core/utils/text_normalizer.dart';
import 'package:nica_consumo/data/letter_templates.dart';
import 'package:nica_consumo/data/seed_guides.dart';

void main() {
  late Map<String, dynamic> law;
  late Map<int, ({String label, String title, String contentNorm})> articles;

  setUpAll(() {
    law = jsonDecode(File('assets/data/ley_842.json').readAsStringSync()) as Map<String, dynamic>;
    articles = {};
    for (final title in (law['titulos'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      for (final chapter in (title['capitulos'] as List<dynamic>).cast<Map<String, dynamic>>()) {
        for (final article in (chapter['articulos'] as List<dynamic>).cast<Map<String, dynamic>>()) {
          articles[article['numero'] as int] = (
            label: article['etiqueta'] as String,
            title: article['titulo'] as String,
            contentNorm: article['contenido_norm'] as String,
          );
        }
      }
    }
  });

  test('la Ley N.º 842 tiene 4 títulos, 17 capítulos y 138 artículos correlativos', () {
    final titles = (law['titulos'] as List<dynamic>).cast<Map<String, dynamic>>();
    final chaptersCount = titles.fold<int>(
      0,
      (sum, title) => sum + (title['capitulos'] as List<dynamic>).length,
    );
    expect(titles, hasLength(4));
    expect(chaptersCount, 17);
    expect(articles.length, 138);
    expect(articles.keys.toList()..sort(), List.generate(138, (index) => index + 1));
  });

  test('las seis guías referencian artículos y plantillas existentes', () {
    expect(kSeedGuides, hasLength(6));
    final guideIds = <String>{};
    final stepIds = <String>{};
    final templateIds = kLetterTemplates.map((template) => template.id).toSet();
    final usedTemplates = <String>{};

    for (final guide in kSeedGuides) {
      expect(guideIds.add(guide.id), isTrue, reason: 'id de guía duplicado: ${guide.id}');
      expect(templateIds, contains(guide.templateId));
      usedTemplates.add(guide.templateId);
      expect(guide.steps, isNotEmpty);
      expect(guide.documents, isNotEmpty);
      expect(guide.whereToClaim, isNotEmpty);
      expect(guide.tips, isNotEmpty);
      expect(guide.legalRefs, isNotEmpty);
      expect(guide.intro.trim(), isNotEmpty);
      expect(guide.summary.trim(), isNotEmpty);
      expect(guide.claimTitle.trim(), isNotEmpty);
      for (final ref in guide.legalRefs) {
        expect(articles, contains(ref), reason: '${guide.id} cita el artículo inexistente $ref');
      }
      for (final step in guide.steps) {
        expect(step.id, startsWith('${guide.id}-'));
        expect(stepIds.add(step.id), isTrue, reason: 'id de paso duplicado: ${step.id}');
        expect(step.text.trim(), isNotEmpty);
      }
    }
    expect(usedTemplates, templateIds);
  });

  test('las seis plantillas citan artículos existentes y tienen solicitud por defecto', () {
    expect(kLetterTemplates, hasLength(6));
    expect(kLetterTemplates.map((template) => template.id).toSet(), hasLength(6));
    for (final template in kLetterTemplates) {
      expect(template.legalArticles, isNotEmpty);
      expect(template.defaultRequest.trim(), isNotEmpty);
      expect(template.subject.trim(), isNotEmpty);
      expect(template.shortTitle.trim(), isNotEmpty);
      for (final ref in template.legalArticles) {
        expect(articles, contains(ref), reason: '${template.id} cita el artículo inexistente $ref');
      }
      expect(template.legalCitation, contains('Ley N.º 842'));
      expect(template.legalCitation, contains(formatArticleList(template.legalArticles)));
    }
    expect(templateById('no-existe').id, 'general');
  });

  test('las sugerencias de búsqueda producen resultados en la ley', () {
    const suggestions = ['energia', 'garantia', 'tarjeta', 'publicidad', 'reclamo'];
    for (final term in suggestions) {
      final tokens = queryTokens(term);
      final hasMatch = articles.values.any((article) {
        final haystack = normalizeForFts('${article.label} ${article.title} ${article.contentNorm}');
        return matchesAllTokens(haystack, tokens);
      });
      expect(hasMatch, isTrue, reason: 'La sugerencia «$term» no tiene artículos.');
    }
    expect(articles, contains(explicitArticleNumber('art. 84')));
  });
}
