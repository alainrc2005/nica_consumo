import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nica_consumo/core/constants/form_keys.dart';
import 'package:nica_consumo/core/utils/date_formatter.dart';
import 'package:nica_consumo/core/utils/highlight_text.dart';
import 'package:nica_consumo/core/utils/text_normalizer.dart';
import 'package:nica_consumo/data/letter_templates.dart';
import 'package:nica_consumo/services/letter_pdf_service.dart';

void main() {
  group('Normalización y consulta FTS4', () {
    test('quita tildes, mayúsculas y signos', () {
      expect(
        normalizeForFts('Energía ELÉCTRICA, ¡corte de luz!'),
        'energia electrica corte de luz',
      );
      expect(normalizeForFts('  ¿Garantía?  '), 'garantia');
      expect(normalizeForFts('niño'), 'nino');
    });

    test('queryTokens ignora palabras vacías, cortas y duplicados', () {
      expect(
        queryTokens('la energía y la energía de la casa'),
        ['energia', 'casa'],
      );
      expect(queryTokens('de la y'), isEmpty);
    });

    test('buildFtsQuery usa prefijos unidos por AND', () {
      expect(buildFtsQuery('Corte de energía'), 'corte* AND energia*');
      expect(buildFtsQuery('la de'), isNull);
      expect(buildFtsQuery('   '), isNull);
    });

    test('detecta referencias explícitas a artículos', () {
      expect(explicitArticleNumber('art. 84'), 84);
      expect(explicitArticleNumber('artículo 100'), 100);
      expect(explicitArticleNumber('ARTICULO 38'), 38);
      expect(explicitArticleNumber('art 1234'), isNull);
      expect(explicitArticleNumber('garantía'), isNull);
    });

    test('matchesAllTokens exige todos los tokens por prefijo', () {
      expect(matchesAllTokens('la garantia del producto', ['garant', 'product']), isTrue);
      expect(matchesAllTokens('la garantia del producto', ['garant', 'energia']), isFalse);
    });
  });

  group('Resaltado y fragmentos', () {
    const base = TextStyle(fontSize: 14);
    const mark = TextStyle(backgroundColor: Color(0xFFFFE08A));

    test('resalta coincidencias ignorando tildes y mayúsculas', () {
      final result = highlightMatches(
        'La energía eléctrica falla.',
        'energia',
        baseStyle: base,
        highlightStyle: mark,
      );
      expect(result.hasMatch, isTrue);
      expect(
        result.spans.map((span) => span.text).toList(),
        ['La ', 'energía', ' eléctrica falla.'],
      );
      expect(result.spans[1].style?.backgroundColor, const Color(0xFFFFE08A));
      expect(result.spans[0].style?.backgroundColor, isNull);
    });

    test('sin coincidencias devuelve el texto completo', () {
      final result = highlightMatches(
        'La energía eléctrica falla.',
        'tarjeta',
        baseStyle: base,
      );
      expect(result.hasMatch, isFalse);
      expect(result.spans, hasLength(1));
      expect(result.spans.single.text, 'La energía eléctrica falla.');
    });

    test('respeta maxLength', () {
      final result = highlightMatches('abcdefghij', 'abc', baseStyle: base, maxLength: 5);
      expect(result.spans.map((span) => span.text).toList(), ['abc', 'de…']);
    });

    test('snippetAround centra el fragmento en la primera coincidencia', () {
      final text = '${'relleno ' * 20}la garantía del producto${' relleno' * 20}';
      final snippet = snippetAround(text, 'garantia', length: 80);
      expect(snippet, contains('garantía'));
      expect(snippet.startsWith('…'), isTrue);
      expect(snippet.endsWith('…'), isTrue);
    });

    test('snippetAround devuelve textos cortos sin cambios', () {
      expect(
        snippetAround('La garantía del producto es de un año.', 'garantia'),
        'La garantía del producto es de un año.',
      );
    });
  });

  group('Fechas y montos', () {
    test('formatLongDate en español', () {
      expect(formatLongDate(DateTime(2026, 12, 25)), '25 de diciembre de 2026');
      expect(formatLongDate(DateTime(2022, 7, 26)), '26 de julio de 2022');
    });

    test('formatShortDate, formatIsoDate y parseDate', () {
      final date = DateTime(2026, 1, 5);
      expect(formatShortDate(date), '05/01/2026');
      expect(formatIsoDate(date), '2026-01-05');
      expect(parseDate('2026-01-05'), DateTime(2026, 1, 5));
      expect(parseDate(''), isNull);
    });

    test('formatMoney con córdobas y dólares', () {
      expect(formatMoney(1234.5, 'NIO'), r'C$ 1,234.50');
      expect(formatMoney(1234567.891, 'USD'), r'US$ 1,234,567.89');
      expect(formatMoney(0.5, 'NIO'), r'C$ 0.50');
    });
  });

  group('Plantillas de cartas', () {
    test('cada plantilla genera su cita legal automática', () {
      final energia = templateById('energia');
      expect(energia.legalArticles, contains(84));
      expect(energia.legalCitation, contains('Ley N.º 842'));
      expect(energia.legalCitation, contains('artículos 6, 9, 10, 22, 24, 26, 84 y 100'));
      expect(templateById('desconocida').id, 'general');
    });

    test('formatArticleList en español', () {
      expect(formatArticleList([84]), '84');
      expect(formatArticleList([6, 9, 10]), '6, 9 y 10');
      expect(formatArticleList(const []), '');
    });

    test('LetterPdfData normaliza el formulario y el nombre de archivo', () {
      final data = LetterPdfData.fromForm(
        template: templateById('energia'),
        letterDate: DateTime(2026, 12, 25, 10, 30, 5),
        form: const {
          LetterFormKeys.nombre: ' Ana Pérez ',
          LetterFormKeys.cedula: '',
          LetterFormKeys.telefono: '8888 8888',
          LetterFormKeys.correo: '',
          LetterFormKeys.ciudad: 'Managua',
          LetterFormKeys.empresa: 'Distribuidora Eléctrica',
          LetterFormKeys.referencia: 'Contrato 123',
          LetterFormKeys.fechaIncidente: '2026-12-01',
          LetterFormKeys.monto: '1,250.50',
          LetterFormKeys.moneda: 'USD',
          LetterFormKeys.descripcion: 'Cobro excesivo en el recibo.',
          LetterFormKeys.solicitud: 'Se revise la facturación.',
        },
      );
      expect(data.senderName, 'Ana Pérez');
      expect(data.recipient, 'Distribuidora Eléctrica');
      expect(data.amount, 1250.50);
      expect(data.currency, 'USD');
      expect(data.incidentDate, DateTime(2026, 12, 1));
      expect(
        data.fileNameBase,
        'NicaConsumo_reclamo_de_energia_electrica_20261225_103005',
      );
      expect(data.pdfFileName, endsWith('.pdf'));
    });

    test('LetterPdfData ignora montos inválidos o vacíos', () {
      final data = LetterPdfData.fromForm(
        template: templateById('agua'),
        form: const {
          LetterFormKeys.nombre: 'Ana Pérez',
          LetterFormKeys.telefono: '88888888',
          LetterFormKeys.ciudad: 'León',
          LetterFormKeys.empresa: 'ENACAL',
          LetterFormKeys.referencia: 'NIS 123',
          LetterFormKeys.fechaIncidente: '2026-12-01',
          LetterFormKeys.monto: 'abc',
          LetterFormKeys.moneda: 'EUR',
          LetterFormKeys.descripcion: 'Fuga.',
          LetterFormKeys.solicitud: 'Reparar.',
        },
      );
      expect(data.amount, isNull);
      expect(data.currency, 'NIO');
    });
  });
}
