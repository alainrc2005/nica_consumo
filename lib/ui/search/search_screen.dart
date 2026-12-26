import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/highlight_text.dart';
import '../../core/utils/text_normalizer.dart';
import '../../data/models/guide.dart';
import '../../data/models/law_models.dart';
import '../../providers/app_providers.dart';
import '../guides/guide_detail_screen.dart';
import '../law/law_reader_screen.dart';
import '../widgets/guide_visuals.dart';

const List<String> _suggestions = [
  'energía',
  'garantía',
  'tarjeta',
  'publicidad',
  'reclamo',
  'art. 84',
];

/// Pestaña 4: búsqueda FTS4 en la Ley N.º 842 y búsqueda simultánea en guías.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  int _requestId = 0;

  String _query = '';
  bool _searching = false;
  bool _hasSearched = false;
  bool _invalidQuery = false;
  List<Article> _articles = const [];
  List<Guide> _guides = const [];

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 200), () => _runSearch(value));
  }

  void _clear() {
    _debounce?.cancel();
    _controller.clear();
    _runSearch('');
    setState(() {});
  }

  void _applySuggestion(String term) {
    _controller.value = TextEditingValue(
      text: term,
      selection: TextSelection.collapsed(offset: term.length),
    );
    _debounce?.cancel();
    setState(() {});
    _runSearch(term);
  }

  void _submit(String value) {
    _debounce?.cancel();
    _runSearch(value);
  }

  Future<void> _runSearch(String raw) async {
    final query = raw.trim();
    final requestId = ++_requestId;

    if (query.isEmpty) {
      if (!mounted) return;
      setState(() {
        _query = '';
        _searching = false;
        _hasSearched = false;
        _invalidQuery = false;
        _articles = const [];
        _guides = const [];
      });
      return;
    }

    final hasTokens = queryTokens(query).isNotEmpty || explicitArticleNumber(query) != null;
    if (!hasTokens) {
      if (!mounted) return;
      setState(() {
        _query = query;
        _searching = false;
        _hasSearched = true;
        _invalidQuery = true;
        _articles = const [];
        _guides = const [];
      });
      return;
    }

    setState(() {
      _query = query;
      _searching = true;
      _invalidQuery = false;
    });

    final lawRepo = ref.read(lawRepositoryProvider);
    final guideRepo = ref.read(guideRepositoryProvider);
    final articlesFuture = lawRepo.searchArticles(query);
    final guidesFuture = guideRepo.searchGuides(query);
    final articles = await articlesFuture;
    final guides = await guidesFuture;
    if (!mounted || requestId != _requestId) return;
    setState(() {
      _articles = articles;
      _guides = guides;
      _searching = false;
      _hasSearched = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Buscar')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onChanged: _onChanged,
              onSubmitted: _submit,
              decoration: InputDecoration(
                hintText: 'Palabra clave o artículo (ej.: garantía, art. 84)',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _controller.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Limpiar búsqueda',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: _clear,
                      ),
              ),
            ),
          ),
          if (_searching) const LinearProgressIndicator(minHeight: 2) else const SizedBox(height: 2),
          Expanded(child: _buildBody(context, scheme)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, ColorScheme scheme) {
    if (!_hasSearched && !_searching) {
      return _SearchIntro(onSuggestion: _applySuggestion);
    }
    if (_searching && _articles.isEmpty && _guides.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_invalidQuery) {
      return _MessagePanel(
        icon: Icons.keyboard_alt_outlined,
        title: 'Escribe una palabra clave',
        message: 'Prueba con un término como «garantía», «tarjeta» o «reclamo», '
            'o escribe un artículo como «art. 84».',
        onSuggestion: _applySuggestion,
      );
    }
    if (_articles.isEmpty && _guides.isEmpty) {
      return _MessagePanel(
        icon: Icons.search_off_rounded,
        title: 'Sin resultados para «$_query»',
        message: 'Revisa la ortografía o usa una palabra más general. No necesitas escribir tildes.',
        onSuggestion: _applySuggestion,
      );
    }

    final titleStyle = Theme.of(context).textTheme.titleSmall!.copyWith(
          fontWeight: FontWeight.w700,
          height: 1.3,
        );
    final snippetStyle = Theme.of(context).textTheme.bodySmall!.copyWith(
          color: scheme.onSurfaceVariant,
          height: 1.42,
        );
    final highlight = searchHighlightColor(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 26),
      children: [
        if (_guides.isNotEmpty) ...[
          _ResultSectionHeader(
            icon: Icons.menu_book_rounded,
            title: 'Guías prácticas',
            count: _guides.length,
          ),
          for (final guide in _guides) ...[
            _GuideResultCard(
              guide: guide,
              query: _query,
              highlight: highlight,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => GuideDetailScreen(guide: guide)),
              ),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 8),
        ],
        if (_articles.isNotEmpty) ...[
          _ResultSectionHeader(
            icon: Icons.gavel_rounded,
            title: 'Ley N.º 842',
            count: _articles.length,
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              'Toca un artículo para leerlo completo en la ley.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          for (final article in _articles) ...[
            _ArticleResultCard(
              article: article,
              query: _query,
              titleStyle: titleStyle,
              snippetStyle: snippetStyle,
              highlight: highlight,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => LawReaderScreen(initialArticle: article.number)),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ],
    );
  }
}

class _SearchIntro extends StatelessWidget {
  const _SearchIntro({required this.onSuggestion});

  final ValueChanged<String> onSuggestion;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: [
        Center(
          child: Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: scheme.primaryContainer.withValues(alpha: 0.7),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.manage_search_rounded, size: 38, color: scheme.primary),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Busca en toda la Ley N.º 842',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          'Encuentra artículos por palabra clave y guías prácticas relacionadas. '
          'La búsqueda ignora tildes y mayúsculas, y funciona sin conexión.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.45,
              ),
        ),
        const SizedBox(height: 22),
        Text(
          'Prueba con',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final term in _suggestions)
              ActionChip(
                label: Text(term),
                onPressed: () => onSuggestion(term),
              ),
          ],
        ),
        const SizedBox(height: 22),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lightbulb_outline_rounded, size: 20, color: scheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'También puedes escribir el número de un artículo: «art. 84», «artículo 100» o «art. 38».',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.45,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MessagePanel extends StatelessWidget {
  const _MessagePanel({
    required this.icon,
    required this.title,
    required this.message,
    required this.onSuggestion,
  });

  final IconData icon;
  final String title;
  final String message;
  final ValueChanged<String> onSuggestion;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
      child: Column(
        children: [
          Icon(icon, size: 46, color: scheme.onSurfaceVariant),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.45,
                ),
          ),
          const SizedBox(height: 18),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final term in _suggestions.take(4))
                ActionChip(
                  label: Text(term),
                  onPressed: () => onSuggestion(term),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ResultSectionHeader extends StatelessWidget {
  const _ResultSectionHeader({required this.icon, required this.title, required this.count});

  final IconData icon;
  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: scheme.primary),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$count ${count == 1 ? 'resultado' : 'resultados'}',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurfaceVariant,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GuideResultCard extends StatelessWidget {
  const _GuideResultCard({
    required this.guide,
    required this.query,
    required this.highlight,
    required this.onTap,
  });

  final Guide guide;
  final String query;
  final Color highlight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final visual = guideVisualFor(guide.id);
    final topicStyle = Theme.of(context).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w700);
    final claimStyle = Theme.of(context).textTheme.bodySmall!.copyWith(
          color: scheme.onSurfaceVariant,
          height: 1.4,
        );
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: visual.color.withValues(alpha: scheme.brightness == Brightness.dark ? 0.24 : 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(visual.icon, size: 22, color: visual.color),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: highlightMatches(
                          guide.topic,
                          query,
                          baseStyle: topicStyle,
                          highlightStyle: topicStyle.copyWith(backgroundColor: highlight, color: scheme.onSurface),
                        ).spans,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text.rich(
                      TextSpan(
                        children: highlightMatches(
                          guide.claimTitle,
                          query,
                          baseStyle: claimStyle,
                          highlightStyle: claimStyle.copyWith(backgroundColor: highlight, color: scheme.onSurface),
                        ).spans,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          'Abrir guía',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: scheme.primary,
                              ),
                        ),
                        const SizedBox(width: 2),
                        Icon(Icons.arrow_forward_rounded, size: 13, color: scheme.primary),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArticleResultCard extends StatelessWidget {
  const _ArticleResultCard({
    required this.article,
    required this.query,
    required this.titleStyle,
    required this.snippetStyle,
    required this.highlight,
    required this.onTap,
  });

  final Article article;
  final String query;
  final TextStyle titleStyle;
  final TextStyle snippetStyle;
  final Color highlight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final snippet = snippetAround(article.content, query);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      article.label,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: scheme.primary,
                          ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${article.titleLabel} · ${article.chapterLabel}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, size: 20, color: scheme.onSurfaceVariant),
                ],
              ),
              const SizedBox(height: 8),
              Text.rich(
                TextSpan(
                  children: highlightMatches(
                    article.title,
                    query,
                    baseStyle: titleStyle,
                    highlightStyle: titleStyle.copyWith(backgroundColor: highlight, color: scheme.onSurface),
                  ).spans,
                ),
              ),
              const SizedBox(height: 5),
              Text.rich(
                TextSpan(
                  children: highlightMatches(
                    snippet,
                    query,
                    baseStyle: snippetStyle,
                    highlightStyle: snippetStyle.copyWith(backgroundColor: highlight, color: scheme.onSurface),
                  ).spans,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
