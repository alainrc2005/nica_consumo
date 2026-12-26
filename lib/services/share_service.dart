import 'package:flutter/widgets.dart';
import 'package:share_plus/share_plus.dart';

Rect? _shareOrigin(BuildContext context) {
  final renderObject = context.findRenderObject();
  if (renderObject is RenderBox && renderObject.hasSize) {
    return renderObject.localToGlobal(Offset.zero) & renderObject.size;
  }
  return null;
}

/// Comparte texto plano (citas legales) con el diálogo nativo del sistema.
Future<ShareResult> shareTextContent(
  BuildContext context, {
  required String text,
  String? subject,
  String? title,
}) {
  return SharePlus.instance.share(
    ShareParams(
      text: text,
      subject: subject,
      title: title,
      sharePositionOrigin: _shareOrigin(context),
    ),
  );
}

/// Comparte un PDF adjunto (por ejemplo, para enviarlo por WhatsApp).
Future<ShareResult> sharePdfFile(
  BuildContext context, {
  required String path,
  required String text,
  String? subject,
}) {
  return SharePlus.instance.share(
    ShareParams(
      files: [XFile(path, mimeType: 'application/pdf')],
      text: text,
      subject: subject,
      title: 'Compartir carta de reclamo',
      sharePositionOrigin: _shareOrigin(context),
    ),
  );
}
