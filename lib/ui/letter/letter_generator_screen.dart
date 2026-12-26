import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/form_keys.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_formatter.dart';
import '../../data/letter_templates.dart';
import '../../data/models/draft_letter.dart';
import '../../providers/app_providers.dart';
import '../../services/letter_pdf_service.dart';
import '../widgets/guide_visuals.dart';
import 'pdf_preview_screen.dart';

/// Pestaña 3: generador de cartas formales de reclamo con plantillas,
/// validación, borradores y vista previa del PDF.
class LetterGeneratorScreen extends ConsumerStatefulWidget {
  const LetterGeneratorScreen({super.key, this.initialDraft});

  /// Si se indica, el formulario se carga con este borrador para editarlo.
  final DraftLetter? initialDraft;

  @override
  ConsumerState<LetterGeneratorScreen> createState() => _LetterGeneratorScreenState();
}

class _LetterGeneratorScreenState extends ConsumerState<LetterGeneratorScreen> {
  static final Set<String> _knownDefaultRequests =
      kLetterTemplates.map((template) => template.defaultRequest).toSet();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _nombre = TextEditingController();
  final TextEditingController _cedula = TextEditingController();
  final TextEditingController _telefono = TextEditingController();
  final TextEditingController _correo = TextEditingController();
  final TextEditingController _ciudad = TextEditingController();
  final TextEditingController _empresa = TextEditingController();
  final TextEditingController _referencia = TextEditingController();
  final TextEditingController _fecha = TextEditingController();
  final TextEditingController _monto = TextEditingController();
  final TextEditingController _descripcion = TextEditingController();
  final TextEditingController _solicitud = TextEditingController();

  String _templateId = kLetterTemplates.first.id;
  String _moneda = 'NIO';
  DateTime? _incidentDate;
  int? _draftId;
  bool _saving = false;
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  @override
  void initState() {
    super.initState();
    final draft = widget.initialDraft;
    if (draft != null) {
      _loadDraft(draft);
    } else {
      _solicitud.text = templateById(_templateId).defaultRequest;
      final requested = ref.read(letterTemplateRequestProvider);
      if (requested != null) {
        _applyTemplateInternal(requested);
        _scheduleClearTemplateRequest();
      }
    }

    ref.listenManual<String?>(
      letterTemplateRequestProvider,
      (previous, next) {
        if (next == null) return;
        _consumeTemplateRequest(next);
      },
    );
  }

  void _loadDraft(DraftLetter draft) {
    _draftId = draft.id;
    final resolved = templateById(draft.templateId);
    _templateId = resolved.id;
    final form = draft.formData;
    String read(String key) => (form[key] ?? '').toString().trim();

    _nombre.text = read(LetterFormKeys.nombre);
    _cedula.text = read(LetterFormKeys.cedula);
    _telefono.text = read(LetterFormKeys.telefono);
    _correo.text = read(LetterFormKeys.correo);
    _ciudad.text = read(LetterFormKeys.ciudad);
    _empresa.text = read(LetterFormKeys.empresa);
    _referencia.text = read(LetterFormKeys.referencia);
    _monto.text = read(LetterFormKeys.monto);
    _descripcion.text = read(LetterFormKeys.descripcion);
    _solicitud.text = read(LetterFormKeys.solicitud);
    if (_solicitud.text.isEmpty) {
      _solicitud.text = resolved.defaultRequest;
    }
    _moneda = read(LetterFormKeys.moneda).toUpperCase() == 'USD' ? 'USD' : 'NIO';
    _incidentDate = parseDate(read(LetterFormKeys.fechaIncidente));
    if (_incidentDate != null) {
      _fecha.text = formatLongDate(_incidentDate!);
    }
  }

  @override
  void dispose() {
    _nombre.dispose();
    _cedula.dispose();
    _telefono.dispose();
    _correo.dispose();
    _ciudad.dispose();
    _empresa.dispose();
    _referencia.dispose();
    _fecha.dispose();
    _monto.dispose();
    _descripcion.dispose();
    _solicitud.dispose();
    super.dispose();
  }

  /// Cambia la plantilla conservando la solicitud solo si fue escrita por el usuario.
  void _applyTemplateInternal(String templateId) {
    final next = templateById(templateId);
    final currentRequest = _solicitud.text.trim();
    final shouldReplaceRequest =
        currentRequest.isEmpty || _knownDefaultRequests.contains(currentRequest);
    _templateId = next.id;
    if (shouldReplaceRequest) {
      _solicitud.text = next.defaultRequest;
    }
  }

  void _selectTemplate(String templateId) {
    if (templateId == _templateId) return;
    setState(() => _applyTemplateInternal(templateId));
    _revalidateIfNeeded();
  }

  void _scheduleClearTemplateRequest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (ref.read(letterTemplateRequestProvider) != null) {
        ref.read(letterTemplateRequestProvider.notifier).state = null;
      }
    });
  }

  void _consumeTemplateRequest(String templateId) {
    if (!mounted) return;
    setState(() => _applyTemplateInternal(templateId));
    _revalidateIfNeeded();
    Future<void>.microtask(() {
      if (!mounted) return;
      if (ref.read(letterTemplateRequestProvider) != null) {
        ref.read(letterTemplateRequestProvider.notifier).state = null;
      }
    });
  }

  void _revalidateIfNeeded() {
    if (_autovalidateMode == AutovalidateMode.disabled) return;
    _formKey.currentState?.validate();
  }

  Future<void> _pickIncidentDate() async {
    FocusScope.of(context).unfocus();
    final now = DateTime.now();
    final initial = _incidentDate ?? now;
    final picked = await showDatePicker(
      context: context,
      locale: const Locale('es'),
      initialDate: initial.isAfter(now) ? now : initial,
      firstDate: DateTime(now.year - 10, 1, 1),
      lastDate: DateTime(now.year + 1, 12, 31),
      helpText: 'Fecha del incidente',
      cancelText: 'Cancelar',
      confirmText: 'Aceptar',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _incidentDate = picked;
      _fecha.text = formatLongDate(picked);
    });
    _revalidateIfNeeded();
  }

  String? _requiredValidator(String? value, String message, {int minLength = 2}) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return message;
    if (text.length < minLength) {
      return 'Escribe al menos $minLength caracteres.';
    }
    return null;
  }

  String? _validateCedula(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return null;
    if (text.length < 5) return 'Revisa la cédula o deja el campo vacío.';
    return null;
  }

  String? _validatePhone(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Escribe un teléfono de contacto.';
    final digits = text.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 8) return 'Escribe al menos 8 dígitos del teléfono.';
    return null;
  }

  String? _validateEmail(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return null;
    final valid = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(text);
    if (!valid) return 'Revisa el correo o deja el campo vacío.';
    return null;
  }

  String? _validateAmount(String? value) {
    final raw = (value ?? '').trim();
    if (raw.isEmpty) return null;
    final parsed = double.tryParse(raw.replaceAll(',', '').replaceAll(' ', ''));
    if (parsed == null || parsed <= 0) {
      return 'Escribe un monto válido mayor que cero.';
    }
    if (parsed > 999999999) return 'El monto parece demasiado alto.';
    return null;
  }

  Map<String, dynamic> _buildFormData() {
    return {
      LetterFormKeys.nombre: _nombre.text.trim(),
      LetterFormKeys.cedula: _cedula.text.trim(),
      LetterFormKeys.telefono: _telefono.text.trim(),
      LetterFormKeys.correo: _correo.text.trim(),
      LetterFormKeys.ciudad: _ciudad.text.trim(),
      LetterFormKeys.empresa: _empresa.text.trim(),
      LetterFormKeys.referencia: _referencia.text.trim(),
      LetterFormKeys.fechaIncidente:
          _incidentDate == null ? '' : formatIsoDate(_incidentDate!),
      LetterFormKeys.monto: _monto.text.trim(),
      LetterFormKeys.moneda: _moneda,
      LetterFormKeys.descripcion: _descripcion.text.trim(),
      LetterFormKeys.solicitud: _solicitud.text.trim(),
    };
  }

  Future<void> _openPreview() async {
    FocusScope.of(context).unfocus();
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) {
      if (_autovalidateMode != AutovalidateMode.onUserInteraction) {
        setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Revisa los campos marcados antes de generar el PDF.')),
      );
      return;
    }
    final data = LetterPdfData.fromForm(
      template: templateById(_templateId),
      form: _buildFormData(),
    );
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => PdfPreviewScreen(data: data)),
    );
  }

  Future<void> _saveDraft() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      final template = templateById(_templateId);
      final name = _nombre.text.trim();
      final recipient = _empresa.text.trim();
      final who = name.isNotEmpty ? name : (recipient.isNotEmpty ? recipient : 'Sin nombre');
      final title = '${template.shortTitle} · $who';
      final data = _buildFormData();
      final repo = ref.read(letterRepositoryProvider);
      final isNew = _draftId == null;
      if (isNew) {
        _draftId = await repo.insertDraft(
          templateId: template.id,
          title: title,
          formData: data,
        );
      } else {
        await repo.updateDraft(
          id: _draftId!,
          templateId: template.id,
          title: title,
          formData: data,
        );
      }
      ref.invalidate(draftsProvider);
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            isNew
                ? 'Borrador guardado. Está en Guardados › Mis Cartas.'
                : 'Borrador actualizado.',
          ),
        ),
      );
    } catch (_) {
      if (mounted) {
        messenger.showSnackBar(
          const SnackBar(content: Text('No se pudo guardar el borrador. Intenta de nuevo.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final template = templateById(_templateId);
    final textTheme = Theme.of(context).textTheme;
    final visual = templateVisualFor(template.id);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.initialDraft != null ? 'Editar borrador' : 'Reclamo'),
            Text(
              'Carta formal · Ley N.º 842',
              style: textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: _autovalidateMode,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _LetterIntro(template: template),
            const SizedBox(height: 16),
            _FormSection(
              title: '1. Tipo de reclamo',
              subtitle: 'Elige la plantilla según el servicio o producto. La carta citará '
                  'automáticamente los artículos de la Ley N.º 842 que corresponden.',
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final item in kLetterTemplates)
                      ChoiceChip(
                        showCheckmark: false,
                        avatar: Icon(
                          iconForTemplate(item.id),
                          size: 17,
                          color: item.id == _templateId ? scheme.primary : scheme.onSurfaceVariant,
                        ),
                        label: Text(item.label),
                        selected: item.id == _templateId,
                        onSelected: (_) => _selectTemplate(item.id),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                _TemplateSummary(template: template),
                const SizedBox(height: 6),
              ],
            ),
            const SizedBox(height: 14),
            _FormSection(
              title: '2. Tus datos',
              subtitle: 'Aparecerán como persona reclamante. Se guardan solo en este teléfono.',
              children: [
                TextFormField(
                  controller: _nombre,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  validator: (value) => _requiredValidator(
                    value,
                    'Escribe tu nombre completo.',
                    minLength: 3,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Nombre completo *',
                    hintText: 'Ej.: María López Hernández',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _cedula,
                  textInputAction: TextInputAction.next,
                  validator: _validateCedula,
                  decoration: const InputDecoration(
                    labelText: 'Cédula de identidad (opcional)',
                    hintText: 'Ej.: 001-010190-0000A',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _telefono,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  validator: _validatePhone,
                  decoration: const InputDecoration(
                    labelText: 'Teléfono *',
                    hintText: 'Ej.: 8888 8888',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _correo,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autocorrect: false,
                  validator: _validateEmail,
                  decoration: const InputDecoration(
                    labelText: 'Correo electrónico (opcional)',
                    hintText: 'Ej.: maria@correo.com',
                    prefixIcon: Icon(Icons.alternate_email_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _ciudad,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  validator: (value) => _requiredValidator(
                    value,
                    'Escribe tu ciudad o municipio.',
                    minLength: 3,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Ciudad o municipio *',
                    hintText: 'Ej.: Managua',
                    prefixIcon: Icon(Icons.location_city_outlined),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _FormSection(
              title: '3. Destinatario y hechos',
              subtitle: '¿A quién reclamas y qué ocurrió? Sé claro con fechas, montos y referencias.',
              children: [
                TextFormField(
                  controller: _empresa,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  validator: (value) => _requiredValidator(
                    value,
                    'Escribe el nombre de la empresa o comercio.',
                    minLength: 3,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Empresa o comercio *',
                    hintText: template.recipientHint,
                    prefixIcon: const Icon(Icons.storefront_outlined),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _referencia,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.next,
                  validator: (value) => _requiredValidator(
                    value,
                    'Escribe la referencia de tu caso.',
                    minLength: 2,
                  ),
                  decoration: InputDecoration(
                    labelText: '${template.referenceLabel} *',
                    hintText: template.referenceHint,
                    prefixIcon: const Icon(Icons.receipt_long_outlined),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _fecha,
                  readOnly: true,
                  onTap: _pickIncidentDate,
                  validator: (_) => _incidentDate == null
                      ? 'Selecciona la fecha en que ocurrió el incidente.'
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Fecha del incidente *',
                    hintText: 'Toca para elegir una fecha',
                    prefixIcon: Icon(Icons.event_outlined),
                    suffixIcon: Icon(Icons.calendar_month_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _monto,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        textInputAction: TextInputAction.next,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                          LengthLimitingTextInputFormatter(15),
                        ],
                        validator: _validateAmount,
                        decoration: const InputDecoration(
                          labelText: 'Monto reclamado (opcional)',
                          hintText: 'Ej.: 1,250.00',
                          prefixIcon: Icon(Icons.payments_outlined),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 126,
                      child: DropdownButtonFormField<String>(
                        initialValue: _moneda,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Moneda',
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 15),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'NIO', child: Text('C\$ NIO')),
                          DropdownMenuItem(value: 'USD', child: Text('US\$ USD')),
                        ],
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() => _moneda = value);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _descripcion,
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 3,
                  maxLines: 6,
                  validator: (value) => _requiredValidator(
                    value,
                    'Describe qué ocurrió.',
                    minLength: 15,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Descripción de los hechos *',
                    hintText: template.descriptionHint,
                    alignLabelWithHint: true,
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(left: 14, right: 8, bottom: 58),
                      child: Icon(Icons.notes_rounded),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _solicitud,
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 3,
                  maxLines: 6,
                  validator: (value) => _requiredValidator(
                    value,
                    'Escribe qué solución solicitas.',
                    minLength: 10,
                  ),
                  decoration: InputDecoration(
                    labelText: '¿Qué solicitas? *',
                    hintText: template.requestHint,
                    helperText: 'Viene redactado según la plantilla; puedes ajustarlo a tu caso.',
                    helperMaxLines: 2,
                    alignLabelWithHint: true,
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(left: 14, right: 8, bottom: 38),
                      child: Icon(Icons.handshake_outlined),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: visual.color.withValues(
                              alpha: scheme.brightness == Brightness.dark ? 0.24 : 0.15,
                            ),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Icon(Icons.gavel_rounded, size: 19, color: visual.color),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Fundamento legal que se incluirá',
                            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      template.legalCitation,
                      style: AppTheme.serif(context, fontSize: 13.5, height: 1.5).copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Los campos marcados con * son obligatorios. La carta se genera en tamaño carta, '
              'lista para imprimir o compartir por WhatsApp.',
              style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _saving ? null : _openPreview,
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: const Text('Vista previa del PDF'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _saving ? null : _saveDraft,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(_draftId == null ? 'Guardar borrador' : 'Actualizar borrador'),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            ),
            const SizedBox(height: 10),
            Text(
              'La vista previa te permite compartir el PDF por WhatsApp, imprimirlo o guardar una copia. '
              'Guardar el borrador conserva los datos del formulario en Guardados › Mis Cartas.',
              textAlign: TextAlign.center,
              style: textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
            ),
            const SizedBox(height: 10),
            Text(
              'NicaConsumo no envía tus datos a ningún servidor ni sustituye la asesoría de un '
              'profesional del derecho.',
              textAlign: TextAlign.center,
              style: textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}

class _LetterIntro extends StatelessWidget {
  const _LetterIntro({required this.template});

  final LetterTemplate template;

  @override
  Widget build(BuildContext context) {
    final visual = templateVisualFor(template.id);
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
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(iconForTemplate(template.id), color: const Color(0xFF00F5D4), size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tu reclamo, por escrito',
                      style: AppTheme.serif(context, fontSize: 22, fontWeight: FontWeight.w700)
                          .copyWith(color: Colors.white, height: 1.2),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Completa el formulario y NicaConsumo redacta una carta formal con la '
                      'fundamentación de la Ley N.º 842, lista para imprimir o enviar por WhatsApp.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12.5,
                        height: 1.42,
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
            children: const [
              _IntroPill(icon: Icons.picture_as_pdf_rounded, label: 'PDF tamaño carta'),
              _IntroPill(icon: Icons.shield_outlined, label: 'Datos solo en tu teléfono'),
              _IntroPill(icon: Icons.wifi_off_rounded, label: '100 % offline'),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(visual.icon, size: 15, color: visual.color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Plantilla activa: ${template.label}',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _IntroPill extends StatelessWidget {
  const _IntroPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFF7DE8FF)),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _FormSection extends StatelessWidget {
  const _FormSection({
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 4,
                  height: 18,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    title,
                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              subtitle,
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.42,
              ),
            ),
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _TemplateSummary extends StatelessWidget {
  const _TemplateSummary({required this.template});

  final LetterTemplate template;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final visual = templateVisualFor(template.id);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(
          alpha: scheme.brightness == Brightness.dark ? 0.55 : 0.55,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(iconForTemplate(template.id), size: 17, color: visual.color),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  template.subject,
                  style: textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.25,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            '${template.subtitle}. Se citarán:',
            style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final number in template.legalArticles)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer.withValues(
                      alpha: scheme.brightness == Brightness.dark ? 0.8 : 0.85,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Art. $number',
                    style: textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
