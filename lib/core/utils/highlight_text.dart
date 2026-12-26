import 'package:flutter/material.dart';

import 'text_normalizer.dart';

/// Resultado de resaltar coincidencias dentro de un texto.
class HighlightedText {
  const HighlightedText(this.spans, {required this.hasMatch});

  final List<TextSpan> spans;
  final bool hasMatch;
}

/// Construye tramos de texto resaltando las coincidencias de [rawQuery].
///
/// La comparación ignora tildes y mayúsculas. Devuelve el texto completo si la
/// consulta no tiene tokens útiles.
HighlightedText highlightMatches(
  String text,
  String rawQuery, {
  required TextStyle baseStyle,
  TextStyle? highlightStyle,
  int? maxLength,
}) {
  final source = maxLength != null && text.length > maxLength
      ? '${text.substring(0, maxLength).trimRight()}…'
      : text;
  final tokens = queryTokens(rawQuery);
  if (tokens.isEmpty || source.isEmpty) {
    return HighlightedText([TextSpan(text: source, style: baseStyle)], hasMatch: false);
  }
  final mapped = _NormalizedText.build(source);
  final ranges = <List<int>>[];
  for (final token in tokens) {
    var from = 0;
    while (true) {
      final index = mapped.normalized.indexOf(token, from);
      if (index < 0) break;
      final end = index + token.length;
      ranges.add([mapped.startMap[index], mapped.endMap[end - 1]]);
      from = index + 1;
    }
  }
  if (ranges.isEmpty) {
    return HighlightedText([TextSpan(text: source, style: baseStyle)], hasMatch: false);
  }
  ranges.sort((a, b) => a[0].compareTo(b[0]));
  final merged = <List<int>>[];
  for (final range in ranges) {
    if (merged.isEmpty || range[0] > merged.last[1]) {
      merged.add([range[0], range[1]]);
    } else if (range[1] > merged.last[1]) {
      merged.last[1] = range[1];
    }
  }
  final spans = <TextSpan>[];
  var cursor = 0;
  for (final range in merged) {
    if (range[0] > cursor) {
      spans.add(TextSpan(text: source.substring(cursor, range[0]), style: baseStyle));
    }
    spans.add(
      TextSpan(
        text: source.substring(range[0], range[1]),
        style: (highlightStyle ?? baseStyle).copyWith(
          backgroundColor: (highlightStyle?.backgroundColor ??
              (baseStyle.color ?? Colors.black).withValues(alpha: 0.0)),
        ),
      ),
    );
    cursor = range[1];
  }
  if (cursor < source.length) {
    spans.add(TextSpan(text: source.substring(cursor), style: baseStyle));
  }
  return HighlightedText(spans, hasMatch: true);
}

/// Extrae un fragmento alrededor de la primera coincidencia de la consulta.
String snippetAround(String text, String rawQuery, {int contextBefore = 55, int length = 190}) {
  final cleaned = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (cleaned.isEmpty) return '';
  final tokens = queryTokens(rawQuery);
  final mapped = _NormalizedText.build(cleaned);
  var firstMatch = -1;
  for (final token in tokens) {
    final index = mapped.normalized.indexOf(token);
    if (index >= 0 && (firstMatch < 0 || index < firstMatch)) firstMatch = index;
  }
  if (firstMatch < 0) {
    return cleaned.length > length ? '${cleaned.substring(0, length).trimRight()}…' : cleaned;
  }
  final matchOriginal = mapped.startMap[firstMatch];
  var start = (matchOriginal - contextBefore).clamp(0, cleaned.length);
  if (start > 0) {
    final space = cleaned.indexOf(' ', start);
    if (space >= 0 && space < matchOriginal) start = space + 1;
  }
  var end = (start + length).clamp(0, cleaned.length);
  if (end < cleaned.length) {
    final space = cleaned.lastIndexOf(' ', end);
    if (space > matchOriginal) end = space;
  }
  final prefix = start > 0 ? '…' : '';
  final suffix = end < cleaned.length ? '…' : '';
  return '$prefix${cleaned.substring(start, end).trim()}$suffix';
}

/// Texto normalizado con mapa de posiciones al texto original.
class _NormalizedText {
  _NormalizedText(this.original, this.normalized, this.startMap, this.endMap);

  final String original;
  final String normalized;
  final List<int> startMap;
  final List<int> endMap;

  static _NormalizedText build(String original) {
    final normalized = StringBuffer();
    final starts = <int>[];
    final ends = <int>[];
    final lower = original.toLowerCase();
    var lastWasSpace = true;
    var index = 0;
    for (final rune in lower.runes) {
      final char = String.fromCharCode(rune);
      final charLength = char.length;
      final mapped = _diacritics(char);
      for (final mappedRune in mapped.runes) {
        final isAlnum = (mappedRune >= 0x61 && mappedRune <= 0x7A) ||
            (mappedRune >= 0x30 && mappedRune <= 0x39);
        if (isAlnum) {
          normalized.writeCharCode(mappedRune);
          starts.add(index);
          ends.add(index + charLength);
          lastWasSpace = false;
        } else if (!lastWasSpace) {
          normalized.write(' ');
          starts.add(index);
          ends.add(index + charLength);
          lastWasSpace = true;
        }
      }
      index += charLength;
    }
    // Recorta el espacio final manteniendo la correspondencia de índices.
    var normalizedString = normalized.toString();
    if (normalizedString.endsWith(' ')) {
      normalizedString = normalizedString.substring(0, normalizedString.length - 1);
      starts.removeLast();
      ends.removeLast();
    }
    return _NormalizedText(original, normalizedString, starts, ends);
  }
}

String _diacritics(String char) {
  // Se reutiliza la tabla mediante normalización carácter a carácter.
  const map = {
    'á': 'a',
    'à': 'a',
    'ä': 'a',
    'â': 'a',
    'ã': 'a',
    'å': 'a',
    'é': 'e',
    'è': 'e',
    'ë': 'e',
    'ê': 'e',
    'í': 'i',
    'ì': 'i',
    'ï': 'i',
    'î': 'i',
    'ó': 'o',
    'ò': 'o',
    'ö': 'o',
    'ô': 'o',
    'õ': 'o',
    'ú': 'u',
    'ù': 'u',
    'ü': 'u',
    'û': 'u',
    'ñ': 'n',
    'ç': 'c',
  };
  return map[char] ?? char;
}

/// Color de fondo suave para coincidencias de búsqueda según el tema.
Color searchHighlightColor(BuildContext context) {
  return Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF00D2FF).withValues(alpha: 0.28)
      : const Color(0xFFFBBF24).withValues(alpha: 0.55);
}
