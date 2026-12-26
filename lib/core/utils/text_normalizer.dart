/// Normalización de texto para búsqueda y resaltado.
///
/// Convierte a minúsculas, elimina tildes y signos, y colapsa espacios.
/// El resultado coincide con el campo `contenido_norm` de `ley_842.json`
/// (el mismo que indexa la tabla virtual FTS4 `articles_fts`).
library;

const Map<String, String> _diacritics = {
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

/// Palabras vacías que se ignoran al construir consultas FTS.
const Set<String> _stopwords = {
  'a',
  'al',
  'algo',
  'algunas',
  'algunos',
  'ante',
  'antes',
  'como',
  'con',
  'contra',
  'cual',
  'cuando',
  'de',
  'del',
  'desde',
  'donde',
  'durante',
  'e',
  'el',
  'ella',
  'ellas',
  'ellos',
  'en',
  'entre',
  'era',
  'erais',
  'eran',
  'eras',
  'eres',
  'es',
  'esa',
  'esas',
  'ese',
  'eso',
  'esos',
  'esta',
  'estas',
  'este',
  'esto',
  'estos',
  'fue',
  'ha',
  'han',
  'hay',
  'la',
  'las',
  'le',
  'les',
  'lo',
  'los',
  'mas',
  'me',
  'mi',
  'mis',
  'mucho',
  'muy',
  'no',
  'nos',
  'o',
  'otra',
  'otras',
  'otro',
  'otros',
  'para',
  'pero',
  'poco',
  'por',
  'porque',
  'que',
  'quien',
  'se',
  'sin',
  'sobre',
  'su',
  'sus',
  'te',
  'tiene',
  'tu',
  'tus',
  'u',
  'un',
  'una',
  'unas',
  'uno',
  'unos',
  'y',
  'ya',
  'yo',
};

/// Minúsculas, sin diacríticos y solo caracteres ASCII alfanuméricos y espacios.
String normalizeForFts(String input) {
  final lower = input.toLowerCase();
  final buffer = StringBuffer();
  var lastWasSpace = true;
  for (final rune in lower.runes) {
    final char = String.fromCharCode(rune);
    final mapped = _diacritics[char] ?? char;
    for (final mappedRune in mapped.runes) {
      final isAlnum = (mappedRune >= 0x61 && mappedRune <= 0x7A) ||
          (mappedRune >= 0x30 && mappedRune <= 0x39);
      if (isAlnum) {
        buffer.writeCharCode(mappedRune);
        lastWasSpace = false;
      } else if (!lastWasSpace) {
        buffer.write(' ');
        lastWasSpace = true;
      }
    }
  }
  return buffer.toString().trim();
}

/// Tokens significativos de una consulta (sin palabras vacías, sin duplicados).
List<String> queryTokens(String rawQuery) {
  final normalized = normalizeForFts(rawQuery);
  if (normalized.isEmpty) return const [];
  final seen = <String>{};
  final tokens = <String>[];
  for (final token in normalized.split(' ')) {
    if (token.length < 2) continue;
    if (_stopwords.contains(token)) continue;
    if (seen.add(token)) tokens.add(token);
    if (tokens.length >= 8) break;
  }
  return tokens;
}

/// Consulta FTS4 con coincidencia por prefijo para cada token.
///
/// Devuelve `null` si la consulta no tiene tokens útiles. Los tokens solo
/// contienen `[a-z0-9]`, por lo que no pueden inyectar operadores FTS.
String? buildFtsQuery(String rawQuery) {
  final tokens = queryTokens(rawQuery);
  if (tokens.isEmpty) return null;
  return tokens.map((token) => '$token*').join(' AND ');
}

/// Detecta consultas del tipo «art 84», «artículo 84» o «art. 84».
int? explicitArticleNumber(String rawQuery) {
  final normalized = normalizeForFts(rawQuery);
  if (normalized.isEmpty) return null;
  final match = RegExp(r'^(?:art|articulo|articulos)\s*(\d{1,3})$').firstMatch(normalized);
  if (match != null) return int.tryParse(match.group(1)!);
  return null;
}

/// Indica si un texto normalizado contiene todos los tokens (por prefijo).
bool matchesAllTokens(String normalizedText, List<String> tokens) {
  if (tokens.isEmpty) return false;
  for (final token in tokens) {
    if (!normalizedText.contains(token)) return false;
  }
  return true;
}
