import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/article_mark.dart';
import '../data/repositories/marks_repository.dart';

class MarksState {
  const MarksState({required this.marks, required this.loaded});

  static const MarksState empty = MarksState(marks: {}, loaded: false);

  final Map<int, ArticleMark> marks;
  final bool loaded;

  ArticleMark? markFor(int articleNumber) => marks[articleNumber];

  String? colorFor(int articleNumber) => marks[articleNumber]?.highlightColor;

  bool isFavorite(int articleNumber) => marks[articleNumber]?.isFavorite ?? false;

  String? noteFor(int articleNumber) => marks[articleNumber]?.note;

  List<ArticleMark> get favorites {
    final list = marks.values.where((mark) => mark.isFavorite).toList();
    list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  List<ArticleMark> get notes {
    final list = marks.values
        .where((mark) => mark.note != null && mark.note!.trim().isNotEmpty)
        .toList();
    list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  MarksState copyWith({Map<int, ArticleMark>? marks, bool? loaded}) {
    return MarksState(marks: marks ?? this.marks, loaded: loaded ?? this.loaded);
  }
}

class MarksNotifier extends StateNotifier<MarksState> {
  MarksNotifier(this._repository) : super(MarksState.empty) {
    _load();
  }

  final MarksRepository _repository;

  Future<void> _load() async {
    try {
      final list = await _repository.getAllMarks();
      if (!mounted) return;
      state = MarksState(
        marks: {for (final mark in list) mark.articleNumber: mark},
        loaded: true,
      );
    } catch (_) {
      if (!mounted) return;
      state = const MarksState(marks: {}, loaded: true);
    }
  }

  ArticleMark _current(int articleNumber) => state.marks[articleNumber] ?? ArticleMark.empty(articleNumber);

  Future<void> _persist(ArticleMark mark) async {
    final next = Map<int, ArticleMark>.from(state.marks);
    if (mark.isEmpty) {
      next.remove(mark.articleNumber);
    } else {
      next[mark.articleNumber] = mark;
    }
    state = state.copyWith(marks: next, loaded: true);
    try {
      if (mark.isEmpty) {
        await _repository.deleteMark(mark.articleNumber);
      } else {
        await _repository.upsertMark(mark);
      }
    } catch (_) {
      await _load();
    }
  }

  Future<void> setColor(int articleNumber, String? color) async {
    final current = _current(articleNumber);
    final updated = ArticleMark(
      articleNumber: articleNumber,
      highlightColor: color,
      isFavorite: current.isFavorite,
      note: current.note,
      updatedAt: DateTime.now(),
    );
    await _persist(updated);
  }

  Future<void> toggleFavorite(int articleNumber) async {
    final current = _current(articleNumber);
    final updated = ArticleMark(
      articleNumber: articleNumber,
      highlightColor: current.highlightColor,
      isFavorite: !current.isFavorite,
      note: current.note,
      updatedAt: DateTime.now(),
    );
    await _persist(updated);
  }

  Future<void> saveNote(int articleNumber, String note) async {
    final current = _current(articleNumber);
    final trimmed = note.trim();
    final updated = ArticleMark(
      articleNumber: articleNumber,
      highlightColor: current.highlightColor,
      isFavorite: current.isFavorite,
      note: trimmed.isEmpty ? null : trimmed,
      updatedAt: DateTime.now(),
    );
    await _persist(updated);
  }

  Future<void> clearArticle(int articleNumber) async {
    final updated = ArticleMark.empty(articleNumber);
    await _persist(updated);
  }
}
