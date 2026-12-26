import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/app_providers.dart';
import '../../providers/settings_provider.dart';
import '../widgets/about_dialog.dart';

/// Ajustes locales: tema, tamaño de letra de la ley, checklist y «Acerca de».
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmClearChecklist(BuildContext context, WidgetRef ref, int count) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Restablecer progreso?'),
        content: Text(
          'Se desmarcarán los $count pasos completados en las guías. Tus favoritos, notas y borradores no se modifican.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Restablecer'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(settingsProvider.notifier).clearChecklist();
    messenger.showSnackBar(const SnackBar(content: Text('Progreso de las guías restablecido.')));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final checkedCount = settings.checkedSteps.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const _SectionLabel('Apariencia'),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tema de la aplicación', style: textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(
                    'Elige claro, oscuro o sigue la configuración del teléfono.',
                    style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      showSelectedIcon: false,
                      style: const ButtonStyle(
                        visualDensity: VisualDensity.compact,
                        padding: WidgetStatePropertyAll(
                          EdgeInsets.symmetric(horizontal: 10),
                        ),
                      ),
                      segments: const [
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.system,
                          label: Text('Sistema'),
                          icon: Icon(Icons.brightness_auto_rounded),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.light,
                          label: Text('Claro'),
                          icon: Icon(Icons.light_mode_outlined),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.dark,
                          label: Text('Oscuro'),
                          icon: Icon(Icons.dark_mode_outlined),
                        ),
                      ],
                      selected: {settings.themeMode},
                      onSelectionChanged: (selection) => notifier.setThemeMode(selection.first),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const _SectionLabel('Lectura de la ley'),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Tamaño de letra',
                          style: textTheme.titleSmall,
                        ),
                      ),
                      Text(
                        '${(settings.readerFontScale * 100).round()} %',
                        style: textTheme.labelLarge?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: settings.readerFontScale,
                    min: SettingsNotifier.minScale,
                    max: SettingsNotifier.maxScale,
                    divisions: 8,
                    label: '${(settings.readerFontScale * 100).round()} %',
                    onChanged: (value) => notifier.setReaderFontScale(value),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLowest.withValues(
                        alpha: scheme.brightness == Brightness.dark ? 0.5 : 1,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Text(
                      'Artículo 100. Todo reclamo ante las personas proveedoras debe elaborarse '
                      'por escrito o por otro medio comprobable.',
                      style: AppTheme.serif(
                        context,
                        fontSize: 16 * settings.readerFontScale,
                        height: 1.55,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Este tamaño se aplica al leer los artículos de la Ley N.º 842. También puedes '
                    'ajustarlo con los botones A- y A+ dentro del lector.',
                    style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const _SectionLabel('Progreso de las guías'),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              leading: Icon(Icons.checklist_rounded, color: scheme.primary),
              title: const Text('Pasos completados'),
              subtitle: Text(
                checkedCount == 0
                    ? 'Aún no has marcado pasos en las guías.'
                    : '$checkedCount ${checkedCount == 1 ? 'paso marcado' : 'pasos marcados'} en tus guías.',
              ),
              trailing: TextButton(
                onPressed: checkedCount == 0
                    ? null
                    : () => _confirmClearChecklist(context, ref, checkedCount),
                child: const Text('Restablecer'),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const _SectionLabel('Datos y privacidad'),
          Card(
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.wifi_off_rounded),
                  title: Text('Funciona 100 % sin internet'),
                  subtitle: Text(
                    'La aplicación no declara permisos de red, no tiene anuncios ni rastreadores y '
                    'no envía tus datos a ningún servidor.',
                  ),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: Icon(Icons.phone_android_rounded, color: scheme.primary),
                  title: const Text('Datos guardados en tu dispositivo'),
                  subtitle: const Text(
                    'Favoritos, notas, borradores, checklist y ajustes se guardan solo en este teléfono.',
                  ),
                ),
                const Divider(height: 1, indent: 56),
                const ListTile(
                  leading: Icon(Icons.description_outlined),
                  title: Text('Fuente legal'),
                  subtitle: Text(
                    'Texto consolidado de la Ley N.º 842, publicada en La Gaceta N.º 137 del 26 de julio de 2022.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const _SectionLabel('Acerca de'),
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              leading: Icon(Icons.info_outline_rounded, color: scheme.primary),
              title: const Text('Acerca de NicaConsumo'),
              subtitle: const Text('Gratis, offline y sin anuncios · Hecha en Nicaragua por NicaSoph'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => showNicaConsumoAbout(context),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'NicaConsumo es una herramienta informativa gratuita. La información se basa en el texto '
            'consolidado de la Ley N.º 842 y no sustituye la asesoría de un profesional del derecho.',
            textAlign: TextAlign.center,
            style: textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: scheme.primary,
            ),
      ),
    );
  }
}
