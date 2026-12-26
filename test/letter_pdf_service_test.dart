import 'package:flutter_test/flutter_test.dart';
import 'package:nica_consumo/core/constants/form_keys.dart';
import 'package:nica_consumo/data/letter_templates.dart';
import 'package:nica_consumo/services/letter_pdf_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('genera una carta PDF tamaño carta con fuentes Lora locales', () async {
    final data = LetterPdfData.fromForm(
      template: templateById('energia'),
      letterDate: DateTime(2026, 12, 25),
      form: const {
        LetterFormKeys.nombre: 'María López Hernández',
        LetterFormKeys.cedula: '001-010190-0000A',
        LetterFormKeys.telefono: '8888 8888',
        LetterFormKeys.correo: 'maria@correo.com',
        LetterFormKeys.ciudad: 'Managua',
        LetterFormKeys.empresa: 'Distribuidora Eléctrica de Nicaragua',
        LetterFormKeys.referencia: 'Contrato 123456 / medidor 987654',
        LetterFormKeys.fechaIncidente: '2026-11-30',
        LetterFormKeys.monto: '1,250.50',
        LetterFormKeys.moneda: 'NIO',
        LetterFormKeys.descripcion:
            'El recibo del mes de noviembre presenta un cobro de 1,250.50 córdobas por consumo '
            'no registrado en el medidor, pese a que el medidor fue revisado por la empresa.',
        LetterFormKeys.solicitud:
            'Se revise y corrija la facturación reclamada y se me acredite el monto cobrado en exceso.',
      },
    );

    final bytes = await const LetterPdfService().buildPdf(data);

    expect(bytes.length, greaterThan(5000));
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });

  test('genera una carta PDF de varias páginas sin errores', () async {
    final longDescription = List.filled(
      40,
      'La empresa incumplió lo ofrecido y no respondió al reclamo presentado oportunamente.',
    ).join(' ');
    final data = LetterPdfData.fromForm(
      template: templateById('producto'),
      letterDate: DateTime(2026, 12, 25),
      form: {
        LetterFormKeys.nombre: 'Juan Pérez',
        LetterFormKeys.telefono: '7777 7777',
        LetterFormKeys.ciudad: 'León',
        LetterFormKeys.empresa: 'Comercial Importadora, S.A.',
        LetterFormKeys.referencia: 'Factura 001-000123',
        LetterFormKeys.fechaIncidente: '2026-10-15',
        LetterFormKeys.monto: '250',
        LetterFormKeys.moneda: 'USD',
        LetterFormKeys.descripcion: longDescription,
        LetterFormKeys.solicitud: 'Se repare el producto sin costo o se devuelva la suma pagada.',
      },
    );

    final bytes = await const LetterPdfService().buildPdf(data);

    expect(bytes.length, greaterThan(5000));
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });
}
