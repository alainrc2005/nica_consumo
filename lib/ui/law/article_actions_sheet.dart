import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/law_models.dart';
import '../../providers/app_providers.dart';
import '../../services/share_service.dart';

/// Copia al portapapeles la cita limpia del artículo.
Future<void> copyArticleQuote(BuildContext context, Article article) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  await Clipboard.setData(ClipboardData(text: article.cleanQuote));
  messenger?.showSnackBar(
    SnackBar(content: Text('Cita del artículo ${article.number} copiada al portapapeles.')),
  );
}

/// Comparte la cita limpia del artículo con el menú nativo del sistema.
Future<void> shareArticleQuote(BuildContext context, Article article) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  try {
    await shareTextContent(
      context,
      text: article.cleanQuote,
      subject: 'Artículo ${article.number} — Ley N.º 842',
      title: 'Compartir cita legal',
    );
  } catch (_) {
    messenger?.showSnackBar(
      const SnackBar(content: Text('No se pudo abrir el menú para compartir.')),
    );
  }
}

/// Hoja inferior con las acciones de un artículo: resaltado, favorito, nota,
/// copiar y compartir.
class ArticleActionsSheet extends ConsumerStatefulWidget {
  const ArticleActionsSheet({super.key, required this.article});

  final Article article;

  @override
  ConsumerState<ArticleActionsSheet> createState() => _ArticleActionsSheetState();
}

class _ArticleActionsSheetState extends ConsumerState<ArticleActionsSheet> {
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(
      text: ref.read(marksProvider).noteFor(widget.article.number) ?? '',
    );
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _saveNote() async {
    final messenger = ScaffoldMessenger.of(context);
    final trimmed = _noteController.text.trim();
    await ref.read(marksProvider.notifier).saveNote(widget.article.number, trimmed);
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(content: Text(trimmed.isEmpty ? 'Nota eliminada.' : 'Nota guardada.')),
    );
  }

  Future<void> _shareQuote() async {
    await shareArticleQuote(context, widget.article);
  }

  @override
  Widget build(BuildContext context) {
    final article = widget.article;
    final mark = ref.watch(marksProvider).markFor(article.number);
    final selectedColor = mark?.highlightColor;
    final isFavorite = mark?.isFavorite ?? false;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    article.label,
                    style: textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    article.title,
                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, height: 1.25),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text('Color de resaltado', style: textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final entry in const [
                  ('blue', 'Azul', AppColors.highlightBlue),
                  ('amber', 'Ámbar', AppColors.highlightAmber),
                  ('sage', 'Salvia', AppColors.highlightSage),
                ])
                  _HighlightOption(
                    label: entry.$2,
                    color: entry.$3,
                    selected: selectedColor == entry.$1,
                    onTap: () => ref.read(marksProvider.notifier).setColor(
                          article.number,
                          selectedColor == entry.$1 ? null : entry.$1,
                        ),
                  ),
                _HighlightOption(
                  label: 'Sin resaltado',
                  color: null,
                  selected: selectedColor == null || selectedColor.isEmpty,
                  onTap: () {
                    if (selectedColor != null) {
                      ref.read(marksProvider.notifier).setColor(article.number, null);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: isFavorite,
              onChanged: (_) => ref.read(marksProvider.notifier).toggleFavorite(article.number),
              secondary: Icon(
                isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: isFavorite ? scheme.error : scheme.onSurfaceVariant,
              ),
              title: const Text('Guardar en favoritos'),
            ),
            const Divider(height: 20),
            Text('Nota personal', style: textTheme.titleSmall),
            const SizedBox(height: 8),
            TextField(
              controller: _noteController,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Ej.: lo voy a citar en mi reclamo de energía…',
                prefixIcon: Icon(Icons.edit_note_rounded),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonalIcon(
                onPressed: _saveNote,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Guardar nota'),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => copyArticleQuote(context, article),
                    icon: const Icon(Icons.copy_rounded),
                    label: const Text('Copiar cita'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _shareQuote,
                    icon: const Icon(Icons.share_rounded),
                    label: const Text('Compartir'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HighlightOption extends StatelessWidget {
  const _HighlightOption({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color? color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = color ?? scheme.outline;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? accent.withValues(alpha: 0.18) : scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? accent : scheme.outlineVariant,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: color ?? Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(color: color ?? scheme.onSurfaceVariant, width: 1.4),
                ),
                child: selected && color != null
                    ? const Icon(Icons.check, size: 11, color: Colors.white)
                    : null,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
