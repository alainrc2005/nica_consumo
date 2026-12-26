import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/law_models.dart';
import '../../providers/app_providers.dart';
import '../widgets/about_dialog.dart';
import 'law_reader_screen.dart';

/// Pestaña 2: índice de la Ley N.º 842 por títulos, capítulos y artículos.
class LawChaptersScreen extends ConsumerWidget {
  const LawChaptersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final structureAsync = ref.watch(lawStructureProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ley N.º 842'),
        actions: [
          IconButton(
            tooltip: 'Información de la ley',
            icon: const Icon(Icons.info_outline_rounded),
            onPressed: () => showLawInfoDialog(context),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: structureAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline_rounded, size: 42, color: scheme.error),
                const SizedBox(height: 12),
                Text('No se pudo cargar la ley.', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                FilledButton.tonalIcon(
                  onPressed: () => ref.invalidate(lawStructureProvider),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
        data: (titles) {
          final chaptersCount = titles.fold<int>(0, (sum, title) => sum + title.chapters.length);
          final articlesCount = titles.fold<int>(0, (sum, title) => sum + title.articleCount);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              _LawHeader(
                chaptersCount: chaptersCount,
                articlesCount: articlesCount,
                titlesCount: titles.length,
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: () => ref.read(selectedTabProvider.notifier).state = 3,
                icon: const Icon(Icons.search_rounded),
                label: const Text('Buscar un artículo o palabra clave'),
              ),
              const SizedBox(height: 22),
              Text(
                'Títulos y capítulos',
                style: AppTheme.serif(context, fontSize: 21, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Toca un título para desplegar sus capítulos y artículos. El texto se lee sin conexión.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.45,
                    ),
              ),
              const SizedBox(height: 12),
              for (final title in titles) ...[
                _TitleTile(title: title),
                const SizedBox(height: 10),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _LawHeader extends StatelessWidget {
  const _LawHeader({
    required this.titlesCount,
    required this.chaptersCount,
    required this.articlesCount,
  });

  final int titlesCount;
  final int chaptersCount;
  final int articlesCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F2942), Color(0xFF153B63), Color(0xFF1C4F82)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0B192C).withValues(alpha: 0.2),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(Icons.gavel_rounded, color: Color(0xFF00F5D4), size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ley N.º 842',
                      style: AppTheme.serif(context, fontSize: 24, fontWeight: FontWeight.w700)
                          .copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Ley de Protección de los Derechos de las Personas Consumidoras y Usuarias',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12.5,
                        height: 1.35,
                        color: Color(0xFFD5E3F3),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _HeaderPill(label: '$titlesCount títulos'),
              _HeaderPill(label: '$chaptersCount capítulos'),
              _HeaderPill(label: '$articlesCount artículos'),
              const _HeaderPill(label: 'Texto consolidado 2022'),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Aprobado el 25 de noviembre de 2021 · Publicado en La Gaceta N.º 137 del 26 de julio de 2022',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              height: 1.4,
              color: Color(0xFFA9C1DC),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderPill extends StatelessWidget {
  const _HeaderPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _TitleTile extends StatelessWidget {
  const _TitleTile({required this.title});

  final LawTitle title;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
        leading: Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            title.number,
            style: TextStyle(
              fontFamily: 'Lora',
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: scheme.onPrimaryContainer,
            ),
          ),
        ),
        title: Text(
          'Título ${title.number}',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            '${title.name}\n${title.chapters.length} ${title.chapters.length == 1 ? 'capítulo' : 'capítulos'} · '
            '${title.articleCount} ${title.articleCount == 1 ? 'artículo' : 'artículos'}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.35,
                ),
          ),
        ),
        children: [
          for (final chapter in title.chapters) ...[
            _ChapterTile(chapter: chapter),
            if (chapter != title.chapters.last) const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _ChapterTile extends StatelessWidget {
  const _ChapterTile({required this.chapter});

  final LawChapter chapter;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: const EdgeInsets.symmetric(horizontal: 12),
        childrenPadding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
        title: Text(
          'Capítulo ${chapter.displayNumber}',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            '${chapter.name} · ${chapter.rangeLabel}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.35,
                  fontSize: 11.5,
                ),
          ),
        ),
        children: [
          for (var index = 0; index < chapter.articles.length; index++) ...[
            if (index > 0) Divider(height: 1, color: scheme.outlineVariant.withValues(alpha: 0.6)),
            _ArticleTile(article: chapter.articles[index]),
          ],
        ],
      ),
    );
  }
}

class _ArticleTile extends StatelessWidget {
  const _ArticleTile({required this.article});

  final ArticleSummary article;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => LawReaderScreen(initialArticle: article.number)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 58,
              padding: const EdgeInsets.symmetric(vertical: 5),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: scheme.primaryContainer.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                'Art. ${article.number}',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.primary,
                    ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                article.title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.3),
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, size: 20, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
