/// Modelos de la Ley N.º 842.
library;

class ArticleSummary {
  const ArticleSummary({
    required this.number,
    required this.label,
    required this.title,
  });

  final int number;
  final String label;
  final String title;
}

class LawChapter {
  const LawChapter({
    required this.id,
    required this.titleId,
    required this.number,
    required this.name,
    required this.sortOrder,
    required this.articles,
  });

  final int id;
  final int titleId;
  final String number;
  final String name;
  final int sortOrder;
  final List<ArticleSummary> articles;

  String get displayNumber => number.toUpperCase() == 'ÚNICO' ? 'Único' : number;

  String get rangeLabel {
    if (articles.isEmpty) return 'Sin artículos';
    final first = articles.first.number;
    final last = articles.last.number;
    if (first == last) return 'Artículo $first';
    return 'Artículos $first–$last';
  }
}

class LawTitle {
  const LawTitle({
    required this.id,
    required this.number,
    required this.name,
    required this.sortOrder,
    required this.chapters,
  });

  final int id;
  final String number;
  final String name;
  final int sortOrder;
  final List<LawChapter> chapters;

  String get displayNumber => 'Título $number';

  int get articleCount => chapters.fold(0, (sum, chapter) => sum + chapter.articles.length);
}

class Article {
  const Article({
    required this.id,
    required this.number,
    required this.label,
    required this.title,
    required this.content,
    required this.contentNorm,
    required this.chapterId,
    required this.chapterNumber,
    required this.chapterName,
    required this.titleNumber,
    required this.titleName,
  });

  final int id;
  final int number;
  final String label;
  final String title;
  final String content;
  final String contentNorm;
  final int chapterId;
  final String chapterNumber;
  final String chapterName;
  final String titleNumber;
  final String titleName;

  String get chapterLabel {
    final isSingle = chapterNumber.toUpperCase() == 'ÚNICO';
    return isSingle ? 'Capítulo Único' : 'Capítulo $chapterNumber';
  }

  String get titleLabel => 'Título $titleNumber';

  /// Cita limpia y completa para copiar o compartir.
  String get cleanQuote {
    final trimmed = content.trim();
    return '«$trimmed»\n\n— Artículo $number ($title). Ley N.º 842, Ley de Protección '
        'de los Derechos de las Personas Consumidoras y Usuarias. Texto consolidado, '
        'La Gaceta N.º 137 del 26 de julio de 2022 (Nicaragua).';
  }

  factory Article.fromMap(Map<String, Object?> map) {
    return Article(
      id: map['id'] as int,
      number: map['number'] as int,
      label: map['label'] as String,
      title: map['title'] as String,
      content: map['content'] as String,
      contentNorm: map['content_norm'] as String,
      chapterId: map['chapter_id'] as int,
      chapterNumber: map['chapter_number'] as String,
      chapterName: map['chapter_name'] as String,
      titleNumber: map['title_number'] as String,
      titleName: map['title_name'] as String,
    );
  }
}
