import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../../core/theme/app_colors.dart';
import '../../services/letter_pdf_service.dart';
import '../../services/share_service.dart';

/// Vista previa del PDF con acciones de compartir (WhatsApp), imprimir y guardar copia.
class PdfPreviewScreen extends StatefulWidget {
  const PdfPreviewScreen({super.key, required this.data});

  final LetterPdfData data;

  @override
  State<PdfPreviewScreen> createState() => _PdfPreviewScreenState();
}

class _PdfPreviewScreenState extends State<PdfPreviewScreen> {
  static const LetterPdfService _service = LetterPdfService();
  late final Future<Uint8List> _pdfFuture;
  bool _busy = false;
  String? _savedFileName;

  @override
  void initState() {
    super.initState();
    _pdfFuture = _service.buildPdf(widget.data);
  }

  Future<Uint8List?> _bytesOrNull() async {
    try {
      return await _pdfFuture;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo generar el PDF. Intenta de nuevo.')),
        );
      }
      return null;
    }
  }

  Future<void> _sharePdf() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final bytes = await _bytesOrNull();
      if (bytes == null) return;
      final tempDir = await getTemporaryDirectory();
      final file = File(p.join(tempDir.path, widget.data.pdfFileName));
      await file.writeAsBytes(bytes, flush: true);
      if (!mounted) return;
      await sharePdfFile(
        context,
        path: file.path,
        text: 'Carta de reclamo formal — ${widget.data.template.shortTitle}. '
            'Generada con NicaConsumo (Ley N.º 842, Nicaragua).',
        subject: widget.data.template.subject,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo compartir el PDF. Puedes guardar una copia.')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _printPdf() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final bytes = await _bytesOrNull();
      if (bytes == null) return;
      await Printing.layoutPdf(
        onLayout: (format) async => bytes,
        name: widget.data.pdfFileName,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo abrir el servicio de impresión.')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveCopy() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final bytes = await _bytesOrNull();
      if (bytes == null) return;
      final docsDir = await getApplicationDocumentsDirectory();
      final cartasDir = Directory(p.join(docsDir.path, 'cartas'));
      if (!await cartasDir.exists()) {
        await cartasDir.create(recursive: true);
      }
      final file = File(p.join(cartasDir.path, widget.data.pdfFileName));
      await file.writeAsBytes(bytes, flush: true);
      if (!mounted) return;
      setState(() => _savedFileName = widget.data.pdfFileName);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Copia guardada en el almacenamiento interno: ${widget.data.pdfFileName}'),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo guardar la copia del PDF.')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Vista previa del PDF'),
            Text(
              widget.data.template.shortTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
      body: FutureBuilder<Uint8List>(
        future: _pdfFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.error_outline_rounded, size: 44, color: scheme.error),
                    const SizedBox(height: 12),
                    Text(
                      'No se pudo generar el PDF.',
                      style: textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Revisa los datos del formulario e intenta nuevamente.',
                      style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 14),
                  Text('Generando carta en PDF…'),
                ],
              ),
            );
          }
          final bytes = snapshot.data!;
          return Column(
            children: [
              Expanded(
                child: PdfPreview(
                  build: (format) async => bytes,
                  initialPageFormat: PdfPageFormat.letter,
                  canChangePageFormat: false,
                  canChangeOrientation: false,
                  canDebug: false,
                  allowPrinting: false,
                  allowSharing: false,
                  useActions: false,
                  pdfFileName: widget.data.pdfFileName,
                  padding: const EdgeInsets.all(10),
                  loadingWidget: const Center(child: CircularProgressIndicator()),
                  scrollViewDecoration: BoxDecoration(
                    color: scheme.surfaceContainerHigh,
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    border: Border(top: BorderSide(color: scheme.outlineVariant)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _busy ? null : _sharePdf,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.whatsapp,
                            foregroundColor: const Color(0xFF062E1B),
                            minimumSize: const Size.fromHeight(52),
                          ),
                          icon: _busy
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.share_rounded),
                          label: const Text('Compartir PDF (WhatsApp y más)'),
                        ),
                      ),
                      const SizedBox(height: 9),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _busy ? null : _printPdf,
                              icon: const Icon(Icons.print_outlined),
                              label: const Text('Imprimir'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _busy ? null : _saveCopy,
                              icon: const Icon(Icons.save_alt_rounded),
                              label: const Text('Guardar copia'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      Text(
                        _savedFileName == null
                            ? 'El botón verde abre el menú para enviar el PDF por WhatsApp, correo u otras apps.'
                            : 'Última copia guardada: $_savedFileName',
                        textAlign: TextAlign.center,
                        style: textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
