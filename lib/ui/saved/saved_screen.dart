import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../data/letter_templates.dart';
import '../../data/models/article_mark.dart';
import '../../data/models/draft_letter.dart';
import '../../data/models/law_models.dart';
import '../../providers/app_providers.dart';
import '../law/law_reader_screen.dart';
import '../letter/letter_generator_screen.dart';
import '../widgets/empty_state.dart';
import '../widgets/guide_visuals.dart';

/// Pestaña 5: favoritos, notas y borradores de cartas guardados en el dispositivo.
class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final marks = ref.watch(marksProvider);
    final scheme = Theme.of(context).colorScheme;
    final favCount = marks.loaded ? marks.favorites.length : 0;
    final notesCount = marks.loaded ? marks.notes.length : 0;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Guardados'),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(46),
            child: TabBar(
              labelColor: scheme.primary,
              unselectedLabelColor: scheme.onSurfaceVariant,
              indicatorColor: scheme.primary,
              indicatorSize: TabBarIndicatorSize.label,
              dividerColor: scheme.outlineVariant,
              labelStyle: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
              unselectedLabelStyle: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
              labelPadding: const EdgeInsets.symmetric(horizontal: 6),
              tabs: [
                Tab(text: favCount > 0 ? 'Favoritos ($favCount)' : 'Favoritos'),
                Tab(text: notesCount > 0 ? 'Notas ($notesCount)' : 'Notas'),
                const Tab(text: 'Mis Cartas'),
              ],
            ),
          ),
        ),
        body: const TabBarView(
          children: [
            _FavoritesTab(),
            _NotesTab(),
            _DraftsTab(),
          ],
        ),
      ),
    );
  }
}

class _FavoritesTab extends ConsumerWidget {
  const _FavoritesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final marks = ref.watch(marksProvider);
    final articlesAsync = ref.watch(allArticlesProvider);
    final index = ref.watch(articleIndexProvider);

    if (!marks.loaded || articlesAsync.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final favorites = marks.favorites;
    if (favorites.isEmpty) {
      return const EmptyState(
        icon: Icons.favorite_border_rounded,
        title: 'Aún no tienes artículos favoritos',
        message: 'Lee la Ley N.º 842 y toca el corazón en un artículo para guardarlo aquí y encontrarlo rápido.',
      );
    }
    final items = <({ArticleMark mark, Article article})>[];
    for (final mark in favorites) {
      final article = index[mark.articleNumber];
      if (article != null) items.add((mark: mark, article: article));
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 26),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final item = items[i];
        return _SavedArticleCard(
          article: item.article,
          mark: item.mark,
          noteMode: false,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => LawReaderScreen(initialArticle: item.article.number)),
          ),
        );
      },
    );
  }
}

class _NotesTab extends ConsumerWidget {
  const _NotesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final marks = ref.watch(marksProvider);
    final articlesAsync = ref.watch(allArticlesProvider);
    final index = ref.watch(articleIndexProvider);

    if (!marks.loaded || articlesAsync.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final notes = marks.notes;
    if (notes.isEmpty) {
      return const EmptyState(
        icon: Icons.sticky_note_2_outlined,
        title: 'Sin notas guardadas',
        message: 'Toca un artículo de la ley y agrega una nota personal para recordar por qué es importante en tu reclamo.',
      );
    }
    final items = <({ArticleMark mark, Article article})>[];
    for (final mark in notes) {
      final article = index[mark.articleNumber];
      if (article != null) items.add((mark: mark, article: article));
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 26),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final item = items[i];
        return _SavedArticleCard(
          article: item.article,
          mark: item.mark,
          noteMode: true,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => LawReaderScreen(initialArticle: item.article.number)),
          ),
        );
      },
    );
  }
}

class _SavedArticleCard extends StatelessWidget {
  const _SavedArticleCard({
    required this.article,
    required this.mark,
    required this.noteMode,
    required this.onTap,
  });

  final Article article;
  final ArticleMark mark;
  final bool noteMode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final highlight = AppColors.highlightFor(mark.highlightColor);
    final excerpt = article.content.replaceAll(RegExp(r'\s+'), ' ').trim();
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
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
                      article.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                          ),
                    ),
                  ),
                  if (highlight != null) ...[
                    const SizedBox(width: 8),
                    Container(
                      width: 15,
                      height: 15,
                      decoration: BoxDecoration(
                        color: highlight,
                        shape: BoxShape.circle,
                        border: Border.all(color: scheme.outlineVariant),
                      ),
                    ),
                  ],
                  if (mark.isFavorite) ...[
                    const SizedBox(width: 6),
                    Icon(Icons.favorite_rounded, size: 17, color: scheme.error),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              if (noteMode && mark.note != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(11, 9, 11, 9),
                  decoration: BoxDecoration(
                    color: scheme.tertiaryContainer.withValues(
                      alpha: scheme.brightness == Brightness.dark ? 0.5 : 0.55,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.sticky_note_2_outlined, size: 17, color: scheme.tertiary),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          mark.note!,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                height: 1.45,
                                color: scheme.onTertiaryContainer,
                              ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Text(
                  excerpt.length > 170 ? '${excerpt.substring(0, 170).trimRight()}…' : excerpt,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.45,
                      ),
                ),
              if (noteMode && mark.note != null) ...[
                const SizedBox(height: 6),
                Text(
                  'Toca para abrir el artículo y editar la nota.',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DraftsTab extends ConsumerWidget {
  const _DraftsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draftsAsync = ref.watch(draftsProvider);
    return draftsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'No se pudieron cargar tus borradores.',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: () => ref.invalidate(draftsProvider),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      ),
      data: (drafts) {
        if (drafts.isEmpty) {
          return EmptyState(
            icon: Icons.edit_document,
            title: 'Aún no tienes cartas guardadas',
            message: 'Redacta una carta en la pestaña Reclamo y guárdala como borrador para encontrarla aquí y seguir editándola.',
            action: FilledButton.tonalIcon(
              onPressed: () => ref.read(selectedTabProvider.notifier).state = 2,
              icon: const Icon(Icons.edit_rounded),
              label: const Text('Ir a Reclamo'),
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 26),
          itemCount: drafts.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) => _DraftCard(draft: drafts[index]),
        );
      },
    );
  }
}

class _DraftCard extends ConsumerWidget {
  const _DraftCard({required this.draft});

  final DraftLetter draft;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Eliminar borrador?'),
        content: Text(
          'Se eliminará «${draft.title}» de este dispositivo. Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(letterRepositoryProvider).deleteDraft(draft.id);
    ref.invalidate(draftsProvider);
    messenger.showSnackBar(const SnackBar(content: Text('Borrador eliminado.')));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final visual = templateVisualFor(draft.templateId);
    final template = templateById(draft.templateId);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => LetterGeneratorScreen(initialDraft: draft)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: visual.color.withValues(alpha: scheme.brightness == Brightness.dark ? 0.24 : 0.15),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(iconForTemplate(draft.templateId), color: visual.color, size: 22),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        draft.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              height: 1.3,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${template.label} · Actualizado ${formatShortDate(draft.updatedAt)}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Toca para editar o generar el PDF.',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Eliminar borrador',
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () => _confirmDelete(context, ref),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
