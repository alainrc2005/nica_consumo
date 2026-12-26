import 'dart:convert';

/// Borrador de carta de reclamo guardado en la base de datos del usuario.
class DraftLetter {
  const DraftLetter({
    required this.id,
    required this.templateId,
    required this.title,
    required this.formData,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String templateId;
  final String title;
  final Map<String, dynamic> formData;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory DraftLetter.fromMap(Map<String, Object?> map) {
    Map<String, dynamic> decoded = <String, dynamic>{};
    final raw = map['form_data'] as String?;
    if (raw != null && raw.isNotEmpty) {
      try {
        final value = jsonDecode(raw);
        if (value is Map) {
          decoded = Map<String, dynamic>.from(value);
        }
      } catch (_) {
        decoded = <String, dynamic>{};
      }
    }
    return DraftLetter(
      id: map['id'] as int,
      templateId: map['template_id'] as String,
      title: map['title'] as String,
      formData: decoded,
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(map['updated_at'] as String? ?? '') ?? DateTime.now(),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'template_id': templateId,
      'title': title,
      'form_data': jsonEncode(formData),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
