import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../data/letter_templates.dart';
import '../../data/models/guide.dart';
import '../../providers/app_providers.dart';
import '../law/law_reader_screen.dart';
import '../widgets/guide_visuals.dart';

/// Detalle de una guía: pasos con checklist, documentos, dónde reclamar,
/// consejos, base legal y acceso directo al generador de cartas.
class GuideDetailScreen extends ConsumerWidget {
  const GuideDetailScreen({super.key, required this.guide});

  final Guide guide;

  void _startLetter(BuildContext context, WidgetRef ref) {
    ref.read(letterTemplateRequestProvider.notifier).state = guide.templateId;
    ref.read(selectedTabProvider.notifier).state = 2;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final articleIndex = ref.watch(articleIndexProvider);
    final visual = guideVisualFor(guide.id);
    final scheme = Theme.of(context).colorScheme;
    final checked = settings.checkedCountForGuide(guide.id);
    final total = guide.steps.length;
    final progress = total == 0 ? 0.0 : checked / total;
    final template = templateById(guide.templateId);

    return Scaffold(
      appBar: AppBar(
        title: Text(guide.topic, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: visual.color.withValues(alpha: scheme.brightness == Brightness.dark ? 0.24 : 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(visual.icon, color: visual.color, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      guide.claimTitle,
                      style: AppTheme.serif(context, fontSize: 22, fontWeight: FontWeight.w700, height: 1.22),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Guía práctica · Ley N.º 842',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.menu_book_rounded, size: 20, color: visual.color),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    guide.intro,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _SectionTitle(
            title: 'Pasos para reclamar',
            trailing: '$checked de $total',
            accent: visual.color,
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: scheme.surfaceContainerHigh,
              valueColor: AlwaysStoppedAnimation<Color>(visual.color),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Marca los pasos que ya completaste. Tu progreso se guarda solo en este dispositivo.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
          ),
          const SizedBox(height: 10),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var index = 0; index < guide.steps.length; index++) ...[
                  if (index > 0) const Divider(height: 1, indent: 14, endIndent: 14),
                  _StepTile(
                    step: guide.steps[index],
                    checked: settings.isStepChecked(guide.steps[index].id),
                    onToggle: () => ref.read(settingsProvider.notifier).toggleStep(guide.steps[index].id),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          _SectionTitle(title: 'Documentos que debes reunir', accent: visual.color),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  for (var index = 0; index < guide.documents.length; index++) ...[
                    if (index > 0) const Divider(height: 1, indent: 44, endIndent: 14),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 1),
                            child: Icon(Icons.description_outlined, size: 19, color: scheme.primary),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              guide.documents[index],
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.42),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          _SectionTitle(title: '¿Dónde reclamar?', accent: visual.color),
          const SizedBox(height: 10),
          for (final entity in guide.whereToClaim) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(Icons.account_balance_outlined, size: 19, color: scheme.primary),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entity.name,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            entity.description,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  height: 1.45,
                                  fontSize: 12.5,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 12),
          _SectionTitle(title: 'Consejos prácticos', accent: visual.color),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
              child: Column(
                children: [
                  for (final tip in guide.tips)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 1),
                            child: Icon(Icons.lightbulb_outline_rounded, size: 18, color: Color(0xFFF59E0B)),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              tip,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.45),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          _SectionTitle(title: 'Base legal · Ley N.º 842', accent: visual.color),
          const SizedBox(height: 10),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var index = 0; index < guide.legalRefs.length; index++) ...[
                  if (index > 0) const Divider(height: 1, indent: 84, endIndent: 12),
                  _LegalRefTile(
                    number: guide.legalRefs[index],
                    title: articleIndex[guide.legalRefs[index]]?.title,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 26),
          FilledButton.icon(
            onPressed: () => _startLetter(context, ref),
            icon: const Icon(Icons.edit_document),
            label: const Text('Redactar carta con esta guía'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
          ),
          const SizedBox(height: 8),
          Text(
            'Se abrirá la pestaña Reclamo con la plantilla «${template.label}» y su base legal.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
          ),
          const SizedBox(height: 14),
          Text(
            'Información basada en el texto consolidado de la Ley N.º 842 (La Gaceta N.º 137 del 26 de julio de 2022). '
            'Esta guía es orientativa y no sustituye asesoría legal.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.accent, this.trailing});

  final String title;
  final Color accent;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 4,
          height: 19,
          decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(4)),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            title,
            style: AppTheme.serif(context, fontSize: 20, fontWeight: FontWeight.w700),
          ),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.primary,
                ),
          ),
      ],
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({required this.step, required this.checked, required this.onToggle});

  final GuideStep step;
  final bool checked;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onToggle,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: checked,
              onChanged: (_) => onToggle(),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
            const SizedBox(width: 2),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  step.text,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        height: 1.45,
                        color: checked ? scheme.onSurfaceVariant : scheme.onSurface,
                        decoration: checked ? TextDecoration.lineThrough : null,
                        decorationColor: scheme.onSurfaceVariant,
                      ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegalRefTile extends StatelessWidget {
  const _LegalRefTile({required this.number, required this.title});

  final int number;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => LawReaderScreen(initialArticle: number)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        child: Row(
          children: [
            Container(
              width: 62,
              padding: const EdgeInsets.symmetric(vertical: 5),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: scheme.primaryContainer.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                'Art. $number',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.primary,
                    ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title ?? 'Artículo $number',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.3),
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 20, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
