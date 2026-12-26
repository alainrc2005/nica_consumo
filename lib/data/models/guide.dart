/// Guía práctica de reclamo basada en la Ley N.º 842.
class Guide {
  const Guide({
    required this.id,
    required this.topic,
    required this.claimTitle,
    required this.summary,
    required this.intro,
    required this.steps,
    required this.documents,
    required this.whereToClaim,
    required this.tips,
    required this.legalRefs,
    required this.templateId,
  });

  final String id;
  final String topic;
  final String claimTitle;
  final String summary;
  final String intro;
  final List<GuideStep> steps;
  final List<String> documents;
  final List<ClaimEntity> whereToClaim;
  final List<String> tips;

  /// Números de artículo de la Ley N.º 842 que sustentan la guía.
  final List<int> legalRefs;

  /// Plantilla de carta sugerida para esta guía.
  final String templateId;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'topic': topic,
      'claimTitle': claimTitle,
      'summary': summary,
      'intro': intro,
      'steps': steps.map((step) => {'id': step.id, 'text': step.text}).toList(),
      'documents': documents,
      'whereToClaim': whereToClaim.map((entity) => {'name': entity.name, 'description': entity.description}).toList(),
      'tips': tips,
      'legalRefs': legalRefs,
      'templateId': templateId,
    };
  }

  factory Guide.fromJson(Map<String, dynamic> json) {
    return Guide(
      id: json['id'] as String,
      topic: json['topic'] as String,
      claimTitle: json['claimTitle'] as String,
      summary: json['summary'] as String,
      intro: json['intro'] as String,
      steps: (json['steps'] as List<dynamic>? ?? const [])
          .map((item) => GuideStep.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
      documents: (json['documents'] as List<dynamic>? ?? const []).map((item) => item as String).toList(),
      whereToClaim: (json['whereToClaim'] as List<dynamic>? ?? const [])
          .map((item) => ClaimEntity.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
      tips: (json['tips'] as List<dynamic>? ?? const []).map((item) => item as String).toList(),
      legalRefs: (json['legalRefs'] as List<dynamic>? ?? const []).map((item) => item as int).toList(),
      templateId: json['templateId'] as String,
    );
  }
}

class GuideStep {
  const GuideStep({required this.id, required this.text});

  final String id;
  final String text;

  factory GuideStep.fromJson(Map<String, dynamic> json) {
    return GuideStep(id: json['id'] as String, text: json['text'] as String);
  }
}

class ClaimEntity {
  const ClaimEntity({required this.name, required this.description});

  final String name;
  final String description;

  factory ClaimEntity.fromJson(Map<String, dynamic> json) {
    return ClaimEntity(name: json['name'] as String, description: json['description'] as String);
  }
}
