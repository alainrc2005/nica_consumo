import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../core/constants/form_keys.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/text_normalizer.dart';
import '../data/letter_templates.dart';

/// Datos ya validados y normalizados que alimentan la carta en PDF.
class LetterPdfData {
  const LetterPdfData({
    required this.template,
    required this.senderName,
    required this.cedula,
    required this.phone,
    required this.email,
    required this.city,
    required this.recipient,
    required this.reference,
    required this.incidentDate,
    required this.amount,
    required this.currency,
    required this.description,
    required this.request,
    required this.letterDate,
  });

  final LetterTemplate template;
  final String senderName;
  final String cedula;
  final String phone;
  final String email;
  final String city;
  final String recipient;
  final String reference;
  final DateTime incidentDate;
  final double? amount;
  final String currency;
  final String description;
  final String request;
  final DateTime letterDate;

  factory LetterPdfData.fromForm({
    required LetterTemplate template,
    required Map<String, dynamic> form,
    DateTime? letterDate,
  }) {
    String read(String key) => (form[key] ?? '').toString().trim();
    final amountRaw = read(LetterFormKeys.monto).replaceAll(',', '');
    final parsedAmount = double.tryParse(amountRaw);
    final currency = read(LetterFormKeys.moneda) == 'USD' ? 'USD' : 'NIO';
    return LetterPdfData(
      template: template,
      senderName: read(LetterFormKeys.nombre),
      cedula: read(LetterFormKeys.cedula),
      phone: read(LetterFormKeys.telefono),
      email: read(LetterFormKeys.correo),
      city: read(LetterFormKeys.ciudad),
      recipient: read(LetterFormKeys.empresa),
      reference: read(LetterFormKeys.referencia),
      incidentDate: parseDate(read(LetterFormKeys.fechaIncidente)) ?? DateTime.now(),
      amount: (parsedAmount != null && parsedAmount > 0) ? parsedAmount : null,
      currency: currency,
      description: read(LetterFormKeys.descripcion),
      request: read(LetterFormKeys.solicitud),
      letterDate: letterDate ?? DateTime.now(),
    );
  }

  /// Nombre de archivo seguro (sin tildes ni espacios) con marca de tiempo.
  String get fileNameBase {
    final slug = normalizeForFts(template.shortTitle).replaceAll(' ', '_');
    final d = letterDate;
    String two(int value) => value.toString().padLeft(2, '0');
    final stamp = '${d.year}${two(d.month)}${two(d.day)}_${two(d.hour)}${two(d.minute)}${two(d.second)}';
    return 'NicaConsumo_${slug}_$stamp';
  }

  String get pdfFileName => '$fileNameBase.pdf';
}

/// Genera la carta formal de reclamo en PDF tamaño carta con fuente Lora.
class LetterPdfService {
  const LetterPdfService();

  static const PdfColor _navy = PdfColor.fromInt(0xFF0F2942);
  static const PdfColor _blue = PdfColor.fromInt(0xFF3B82F6);
  static const PdfColor _muted = PdfColor.fromInt(0xFF4B5B70);

  Future<Uint8List> buildPdf(LetterPdfData data) async {
    final regularData = await rootBundle.load('assets/fonts/Lora-Regular.ttf');
    final boldData = await rootBundle.load('assets/fonts/Lora-Bold.ttf');
    final italicData = await rootBundle.load('assets/fonts/Lora-Italic.ttf');
    final regular = pw.Font.ttf(regularData);
    final bold = pw.Font.ttf(boldData);
    final italic = pw.Font.ttf(italicData);
    final theme = pw.ThemeData.withFont(
      base: regular,
      bold: bold,
      italic: italic,
      boldItalic: bold,
    );

    final doc = pw.Document(
      title: data.template.subject,
      author: data.senderName,
      subject: data.template.shortTitle,
      creator: 'NicaConsumo',
      producer: 'NicaConsumo (pdf)',
      theme: theme,
    );

    final body = pw.TextStyle(fontSize: 11, lineSpacing: 3.2, color: PdfColors.black);
    final bodyJustified = body.copyWith();

    doc.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.letter,
          margin: const pw.EdgeInsets.fromLTRB(58, 52, 58, 50),
          theme: theme,
        ),
        header: (context) {
          if (context.pageNumber == 1) return pw.SizedBox();
          return pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 14),
            padding: const pw.EdgeInsets.only(bottom: 6),
            decoration: const pw.BoxDecoration(
              border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300, width: 0.6)),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'Reclamo formal · ${data.senderName}',
                  style: const pw.TextStyle(fontSize: 8.5, color: _muted),
                ),
                pw.Text(
                  'Ley N.º 842',
                  style: pw.TextStyle(fontSize: 8.5, color: _muted, fontWeight: pw.FontWeight.bold),
                ),
              ],
            ),
          );
        },
        footer: (context) => pw.Container(
          alignment: pw.Alignment.centerRight,
          margin: const pw.EdgeInsets.only(top: 12),
          child: pw.Text(
            'NicaConsumo · Ley N.º 842 · Página ${context.pageNumber}',
            style: const pw.TextStyle(fontSize: 8, color: _muted),
          ),
        ),
        build: (context) => [
          // Lugar y fecha
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text(
              '${data.city}, ${formatLongDate(data.letterDate)}',
              style: body,
            ),
          ),
          pw.SizedBox(height: 18),
          // Destinatario
          pw.Text('Señores:', style: body),
          pw.SizedBox(height: 2),
          pw.Text(data.recipient, style: body.copyWith(fontWeight: pw.FontWeight.bold)),
          pw.Text('Atención: Servicio al Cliente / Atención al Usuario', style: body.copyWith(fontSize: 10, color: _muted)),
          pw.SizedBox(height: 2),
          pw.Text('Presente.', style: body),
          pw.SizedBox(height: 16),
          // Asunto
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(vertical: 8, horizontal: 10),
            decoration: const pw.BoxDecoration(
              color: PdfColor.fromInt(0xFFF1EEE6),
              border: pw.Border(
                left: pw.BorderSide(color: _blue, width: 3),
              ),
            ),
            child: pw.Text(
              'ASUNTO: ${data.template.subject}',
              style: body.copyWith(fontWeight: pw.FontWeight.bold, fontSize: 11),
            ),
          ),
          pw.SizedBox(height: 16),
          pw.Text('Estimados señores:', style: body),
          pw.SizedBox(height: 8),
          pw.Text(
            _introParagraph(data),
            style: bodyJustified,
            textAlign: pw.TextAlign.justify,
            overflow: pw.TextOverflow.span,
          ),
          pw.SizedBox(height: 12),
          _referenceTable(data),
          pw.SizedBox(height: 2),
          _sectionTitle('HECHOS'),
          pw.Text(
            data.description,
            style: bodyJustified,
            textAlign: pw.TextAlign.justify,
            overflow: pw.TextOverflow.span,
          ),
          _sectionTitle('FUNDAMENTO LEGAL'),
          pw.Text(
            data.template.legalCitation,
            style: bodyJustified,
            textAlign: pw.TextAlign.justify,
            overflow: pw.TextOverflow.span,
          ),
          pw.SizedBox(height: 7),
          pw.Text(
            'Los hechos descritos afectan los derechos e intereses que la Ley N.º 842 reconoce a las '
            'personas consumidoras y usuarias, por lo que solicito que este reclamo sea tramitado conforme '
            'a derecho y resuelto por escrito dentro de los plazos legales.',
            style: bodyJustified,
            textAlign: pw.TextAlign.justify,
            overflow: pw.TextOverflow.span,
          ),
          _sectionTitle('SOLICITUD'),
          pw.Text(
            'En virtud de lo anterior, solicito respetuosamente: ${data.request}',
            style: bodyJustified,
            textAlign: pw.TextAlign.justify,
            overflow: pw.TextOverflow.span,
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            'Asimismo, solicito que se me entregue constancia de recepción de este reclamo y que la '
            'respuesta me sea notificada por escrito al teléfono ${data.phone}'
            '${data.email.isNotEmpty ? ' o al correo electrónico ${data.email}' : ''}.',
            style: bodyJustified,
            textAlign: pw.TextAlign.justify,
            overflow: pw.TextOverflow.span,
          ),
          _sectionTitle('ANEXOS'),
          pw.Text(
            'Se acompañan copia de cédula de identidad (si aplica), factura o recibo, contrato o '
            'referencia del servicio, comprobantes de pago y demás evidencia del incidente.',
            style: bodyJustified,
            textAlign: pw.TextAlign.justify,
            overflow: pw.TextOverflow.span,
          ),
          pw.SizedBox(height: 22),
          pw.Text('Sin otro particular, le saludo atentamente.', style: body),
          pw.SizedBox(height: 40),
          pw.Text('_______________________________________', style: body.copyWith(color: _muted)),
          pw.SizedBox(height: 4),
          pw.Text(data.senderName, style: body.copyWith(fontWeight: pw.FontWeight.bold)),
          if (data.cedula.isNotEmpty) pw.Text('Cédula de identidad: ${data.cedula}', style: body),
          pw.Text('Teléfono: ${data.phone}', style: body),
          if (data.email.isNotEmpty) pw.Text('Correo electrónico: ${data.email}', style: body),
          pw.SizedBox(height: 18),
          pw.Container(
            padding: const pw.EdgeInsets.only(top: 8),
            decoration: const pw.BoxDecoration(
              border: pw.Border(top: pw.BorderSide(color: PdfColors.grey300, width: 0.6)),
            ),
            child: pw.Text(
              'Carta redactada con NicaConsumo, herramienta gratuita y 100 % offline. Su contenido '
              'no constituye asesoría legal.',
              style: const pw.TextStyle(fontSize: 8, color: _muted),
            ),
          ),
        ],
      ),
    );
    return doc.save();
  }

  String _introParagraph(LetterPdfData data) {
    final buffer = StringBuffer('Yo, ${data.senderName}, mayor de edad, ');
    if (data.cedula.isNotEmpty) {
      buffer.write('con cédula de identidad número ${data.cedula}, ');
    }
    buffer.write('con domicilio en ${data.city}, teléfono ${data.phone}');
    if (data.email.isNotEmpty) {
      buffer.write(', correo electrónico ${data.email}');
    }
    buffer.write(
      ', por medio de la presente me dirijo a ustedes para presentar reclamo formal conforme a la '
      'Ley N.º 842, Ley de Protección de los Derechos de las Personas Consumidoras y Usuarias, '
      'con base en los siguientes hechos:',
    );
    return buffer.toString();
  }

  pw.Widget _sectionTitle(String title) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(top: 14, bottom: 5),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              letterSpacing: 0.9,
              color: _navy,
            ),
          ),
          pw.SizedBox(height: 2),
          pw.Container(width: 26, height: 1.4, color: _blue),
        ],
      ),
    );
  }

  pw.Widget _referenceTable(LetterPdfData data) {
    final rows = <pw.TableRow>[
      _infoRow('Referencia', data.reference),
      _infoRow('Fecha del incidente', formatLongDate(data.incidentDate)),
      if (data.amount != null)
        _infoRow('Monto reclamado', formatMoney(data.amount!, data.currency)),
    ];
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: pw.BoxDecoration(
        color: const PdfColor.fromInt(0xFFF9F7F2),
        borderRadius: pw.BorderRadius.circular(4),
        border: pw.Border.all(color: PdfColors.grey300, width: 0.6),
      ),
      child: pw.Table(
        columnWidths: const {
          0: pw.FlexColumnWidth(2),
          1: pw.FlexColumnWidth(4),
        },
        children: rows,
      ),
    );
  }

  pw.TableRow _infoRow(String label, String value) {
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 2.5),
          child: pw.Text(
            label,
            style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: _navy),
          ),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 2.5),
          child: pw.Text(value, style: const pw.TextStyle(fontSize: 10)),
        ),
      ],
    );
  }
}
