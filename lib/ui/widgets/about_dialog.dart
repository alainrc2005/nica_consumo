import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';

const String kNicaSophUrl = 'https://www.nicasoph.com';

/// Diálogo «Acerca de NicaConsumo» con enlace a NicaSoph.
Future<void> showNicaConsumoAbout(BuildContext context) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final scheme = Theme.of(context).colorScheme;
  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        scrollable: true,
        contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.asset(
                'assets/images/nicasoph_logo.png',
                width: 70,
                height: 70,
                fit: BoxFit.contain,
                semanticLabel: 'Logotipo de NicaSoph',
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'NicaConsumo',
              style: Theme.of(dialogContext).textTheme.titleLarge?.copyWith(
                    fontFamily: 'Lora',
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              'Versión 1.0.0',
              style: Theme.of(dialogContext).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Consulta la Ley N.º 842 de Nicaragua, sigue guías prácticas de reclamo y redacta '
              'cartas formales en PDF. Funciona 100 % sin internet.',
              style: Theme.of(dialogContext).textTheme.bodyMedium,
            ),
            const SizedBox(height: 14),
            const Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _AboutChip(icon: Icons.wifi_off_rounded, label: '100 % offline'),
                _AboutChip(icon: Icons.money_off_rounded, label: 'Gratis, sin anuncios'),
                _AboutChip(icon: Icons.lock_outline_rounded, label: 'Sin permisos de red'),
                _AboutChip(icon: Icons.phone_android_rounded, label: 'Datos solo en tu teléfono'),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Hecha en Nicaragua por NicaSoph.',
              style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 2),
            InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: () => _openNicaSoph(dialogContext, messenger),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  'www.nicasoph.com',
                  style: TextStyle(
                    color: scheme.primary,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                    decorationColor: scheme.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Fuente legal: texto consolidado de la Ley N.º 842, La Gaceta N.º 137 del 26 de julio de 2022. '
              'NicaConsumo es una herramienta informativa y no sustituye la asesoría de un profesional del derecho.',
              style: Theme.of(dialogContext).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      );
    },
  );
}

Future<void> _openNicaSoph(BuildContext context, ScaffoldMessengerState? messenger) async {
  var opened = false;
  try {
    opened = await launchUrl(Uri.parse(kNicaSophUrl), mode: LaunchMode.externalApplication);
  } catch (_) {
    opened = false;
  }
  if (!opened) {
    messenger?.showSnackBar(
      const SnackBar(content: Text('No se pudo abrir el navegador. Visita www.nicasoph.com')),
    );
  }
  if (context.mounted) {
    Navigator.of(context).maybePop();
  }
}

/// Información de la fuente legal mostrada desde la pestaña de la ley.
Future<void> showLawInfoDialog(BuildContext context) {
  final scheme = Theme.of(context).colorScheme;
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final textTheme = Theme.of(dialogContext).textTheme;
      return AlertDialog(
        title: const Text('Ley N.º 842'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ley de Protección de los Derechos de las Personas Consumidoras y Usuarias',
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              _LawFact(icon: Icons.account_tree_outlined, text: '4 títulos y 17 capítulos'),
              const _LawFact(icon: Icons.format_list_numbered_rounded, text: '138 artículos'),
              const _LawFact(icon: Icons.verified_outlined, text: 'Texto consolidado aprobado el 25 de noviembre de 2021'),
              const _LawFact(icon: Icons.newspaper_rounded, text: 'Publicado en La Gaceta N.º 137 del 26 de julio de 2022'),
              const _LawFact(icon: Icons.language_rounded, text: 'Nicaragua'),
              const SizedBox(height: 12),
              Text(
                'El texto se incluye íntegro en la aplicación a partir del documento oficial consolidado. '
                'Esta herramienta es informativa y no sustituye asesoría legal.',
                style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Entendido'),
          ),
        ],
      );
    },
  );
}

class _AboutChip extends StatelessWidget {
  const _AboutChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.success(context)),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _LawFact extends StatelessWidget {
  const _LawFact({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 18, color: scheme.primary),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
