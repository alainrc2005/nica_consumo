import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/article_mark.dart';
import '../../data/models/law_models.dart';
import '../../providers/app_providers.dart';
import '../../providers/settings_provider.dart';
import '../widgets/about_dialog.dart';
import 'article_actions_sheet.dart';

/// Lector serif de la Ley N.º 842 con navegación anterior/siguiente,
/// tamaño de letra ajustable y acciones de resaltado, nota, favorito y cita.
class LawReaderScreen extends ConsumerStatefulWidget {
  const LawReaderScreen({super.key, required this.initialArticle});

  final int initialArticle;

  @override
  ConsumerState<LawReaderScreen> createState() => _LawReaderScreenState();
}

class _LawReaderScreenState extends ConsumerState<LawReaderScreen> {
  PageController? _controller;
  int _currentPage = 0;
  int _initialIndex = 0;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _ensureController(List<Article> articles) {
    if (_controller != null) return;
    var index = articles.indexWhere((article) => article.number == widget.initialArticle);
    if (index < 0) index = 0;
    _initialIndex = index;
    _currentPage = index;
    _controller = PageController(initialPage: _initialIndex);
  }

  void _goToPage(int index) {
    final controller = _controller;
    if (controller == null) return;
    controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 230),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _openActions(Article article) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ArticleActionsSheet(article: article),
    );
  }

  @override
  Widget build(BuildContext context) {
    final articlesAsync = ref.watch(allArticlesProvider);
    final settings = ref.watch(settingsProvider);
    final marks = ref.watch(marksProvider);
    final scheme = Theme.of(context).colorScheme;

    return articlesAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, stackTrace) => Scaffold(
        appBar: AppBar(title: const Text('Ley N.º 842')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline_rounded, size: 42, color: scheme.error),
                const SizedBox(height: 12),
                const Text('No se pudo abrir el texto de la ley.'),
                const SizedBox(height: 12),
                FilledButton.tonalIcon(
                  onPressed: () => ref.invalidate(allArticlesProvider),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
      ),
      data: (articles) {
        if (articles.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Ley N.º 842')),
            body: const Center(child: Text('No hay artículos disponibles.')),
          );
        }
        _ensureController(articles);
        final safeIndex = _currentPage.clamp(0, articles.length - 1);
        final article = articles[safeIndex];
        final mark = marks.markFor(article.number);
        final isFavorite = mark?.isFavorite ?? false;
        final highlightColor = AppColors.highlightFor(mark?.highlightColor);
        final canDecrease = settings.readerFontScale > SettingsNotifier.minScale + 0.001;
        final canIncrease = settings.readerFontScale < SettingsNotifier.maxScale - 0.001;

        return Scaffold(
          appBar: AppBar(
            title: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Ley N.º 842'),
                Text(
                  'Artículo ${article.number} de ${articles.length}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Información de la ley',
                icon: const Icon(Icons.info_outline_rounded),
                onPressed: () => showLawInfoDialog(context),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: PageView.builder(
            controller: _controller,
            itemCount: articles.length,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemBuilder: (context, index) {
              final pageArticle = articles[index];
              final pageMark = marks.markFor(pageArticle.number);
              return _ArticlePage(
                article: pageArticle,
                mark: pageMark,
                fontScale: settings.readerFontScale,
                index: index,
                total: articles.length,
                onTap: () => _openActions(pageArticle),
              );
            },
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Container(
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                border: Border(top: BorderSide(color: scheme.outlineVariant)),
              ),
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Reducir letra',
                        onPressed: canDecrease
                            ? () => ref.read(settingsProvider.notifier).adjustReaderFontScale(-0.1)
                            : null,
                        icon: const Text(
                          'A-',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                        ),
                      ),
                      Text(
                        '${(settings.readerFontScale * 100).round()} %',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                      IconButton(
                        tooltip: 'Aumentar letra',
                        onPressed: canIncrease
                            ? () => ref.read(settingsProvider.notifier).adjustReaderFontScale(0.1)
                            : null,
                        icon: const Text(
                          'A+',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Resaltar, nota o compartir',
                        onPressed: () => _openActions(article),
                        icon: Icon(
                          Icons.border_color_rounded,
                          color: highlightColor,
                        ),
                      ),
                      IconButton(
                        tooltip: isFavorite ? 'Quitar de favoritos' : 'Guardar en favoritos',
                        onPressed: () => ref.read(marksProvider.notifier).toggleFavorite(article.number),
                        icon: Icon(
                          isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          color: isFavorite ? scheme.error : null,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Compartir cita',
                        onPressed: () => shareArticleQuote(context, article),
                        icon: const Icon(Icons.share_outlined),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: safeIndex > 0 ? () => _goToPage(safeIndex - 1) : null,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 44),
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                            ),
                            icon: const Icon(Icons.chevron_left_rounded),
                            label: const Text('Anterior'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: safeIndex < articles.length - 1 ? () => _goToPage(safeIndex + 1) : null,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 44),
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                            ),
                            icon: const Icon(Icons.chevron_right_rounded),
                            iconAlignment: IconAlignment.end,
                            label: const Text('Siguiente'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ArticlePage extends StatelessWidget {
  const _ArticlePage({
    required this.article,
    required this.mark,
    required this.fontScale,
    required this.index,
    required this.total,
    required this.onTap,
  });

  final Article article;
  final ArticleMark? mark;
  final double fontScale;
  final int index;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final highlight = AppColors.highlightFor(mark?.highlightColor);
    final isDark = scheme.brightness == Brightness.dark;
    final paragraphs = article.content
        .split(RegExp(r'\n+'))
        .map((paragraph) => paragraph.trim())
        .where((paragraph) => paragraph.isNotEmpty)
        .toList(growable: false);
    final bodyStyle = AppTheme.serif(
      context,
      fontSize: 17.5 * fontScale,
      height: 1.66,
    );
    final cardColor = highlight != null
        ? highlight.withValues(alpha: isDark ? 0.16 : 0.12)
        : scheme.surfaceContainerLow;
    final borderColor = highlight ?? scheme.outlineVariant;
    final titleScale = fontScale > 1.2 ? 1.2 : fontScale;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  article.label,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.onPrimary,
                      ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Text(
                  'Ley 842 · Texto consolidado 2022',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ),
              if (highlight != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: highlight.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Resaltado ${AppColors.highlightLabel(mark!.highlightColor!).toLowerCase()}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurface,
                        ),
                  ),
                ),
              if (mark?.isFavorite ?? false)
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: scheme.error.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.favorite_rounded, size: 15, color: scheme.error),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            article.title,
            style: AppTheme.serif(
              context,
              fontSize: 22 * titleScale,
              fontWeight: FontWeight.w700,
              height: 1.28,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${article.titleLabel} · ${article.chapterLabel} · ${article.chapterName}',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.4,
                ),
          ),
          const SizedBox(height: 16),
          Material(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: onTap,
              child: Ink(
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: highlight != null ? borderColor.withValues(alpha: 0.65) : borderColor,
                    width: highlight != null ? 1.5 : 1,
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.touch_app_outlined, size: 15, color: scheme.onSurfaceVariant),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            highlight != null
                                ? 'Toca el texto para cambiar el resaltado, la nota o compartir'
                                : 'Toca el texto para resaltar, guardar nota, copiar o compartir',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  height: 1.3,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    for (var i = 0; i < paragraphs.length; i++)
                      Padding(
                        padding: EdgeInsets.only(bottom: i == paragraphs.length - 1 ? 0 : 12),
                        child: Text(
                          paragraphs[i],
                          style: bodyStyle,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (mark?.note != null) ...[
            const SizedBox(height: 14),
            Material(
              color: scheme.tertiaryContainer.withValues(alpha: isDark ? 0.55 : 0.6),
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.sticky_note_2_outlined, size: 19, color: scheme.tertiary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Nota personal',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: scheme.onTertiaryContainer,
                                  ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              mark!.note!,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    height: 1.45,
                                    color: scheme.onTertiaryContainer,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Center(
            child: Text(
              'Artículo ${article.number} de $total · desliza o usa los botones para navegar',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
