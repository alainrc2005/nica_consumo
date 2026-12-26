/// Marca personal de un artículo: color de resaltado, favorito y nota.
class ArticleMark {
  const ArticleMark({
    required this.articleNumber,
    required this.highlightColor,
    required this.isFavorite,
    required this.note,
    required this.updatedAt,
  });

  final int articleNumber;

  /// `'blue'`, `'amber'`, `'sage'` o `null`.
  final String? highlightColor;
  final bool isFavorite;
  final String? note;
  final DateTime updatedAt;

  ArticleMark.empty(this.articleNumber)
      : highlightColor = null,
        isFavorite = false,
        note = null,
        updatedAt = DateTime.fromMillisecondsSinceEpoch(0);

  bool get isEmpty =>
      (highlightColor == null || highlightColor!.isEmpty) &&
      !isFavorite &&
      (note == null || note!.trim().isEmpty);

  ArticleMark copyWith({
    String? highlightColor,
    bool clearHighlight = false,
    bool? isFavorite,
    String? note,
    bool clearNote = false,
    DateTime? updatedAt,
  }) {
    return ArticleMark(
      articleNumber: articleNumber,
      highlightColor: clearHighlight ? null : (highlightColor ?? this.highlightColor),
      isFavorite: isFavorite ?? this.isFavorite,
      note: clearNote ? null : (note ?? this.note),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory ArticleMark.fromMap(Map<String, Object?> map) {
    final noteValue = map['note'] as String?;
    return ArticleMark(
      articleNumber: map['article_number'] as int,
      highlightColor: map['highlight_color'] as String?,
      isFavorite: (map['is_favorite'] as int? ?? 0) == 1,
      note: (noteValue == null || noteValue.trim().isEmpty) ? null : noteValue,
      updatedAt: DateTime.tryParse(map['updated_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'article_number': articleNumber,
      'highlight_color': highlightColor,
      'is_favorite': isFavorite ? 1 : 0,
      'note': note,
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
