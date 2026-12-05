enum StepType {
  lesson,
  practice;

  static StepType parse(String value) => StepType.values.firstWhere(
    (type) => type.name == value,
    orElse: () => throw FormatException('Unknown step type "$value"'),
  );
}

/// Where a step leads: `lesson:<lessonId>` or `screen:<screenId>`.
class StepTarget {
  const StepTarget({required this.kind, required this.id, required this.raw});

  factory StepTarget.parse(String value) {
    final parts = value.split(':');
    if (parts.length != 2 || parts.any((p) => p.isEmpty)) {
      throw FormatException('Bad target "$value", expected "kind:id"');
    }
    return StepTarget(kind: parts[0], id: parts[1], raw: value);
  }

  static const lessonKind = 'lesson';
  static const screenKind = 'screen';

  final String kind;
  final String id;

  /// The original `kind:id` string.
  final String raw;
}

class RouteStep {
  const RouteStep({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.target,
    required this.cta,
    required this.glyph,
    this.duration,
    this.tag,
  });

  factory RouteStep.fromJson(Map<String, Object?> json) => RouteStep(
    id: json['id']! as String,
    type: StepType.parse(json['type']! as String),
    title: json['title']! as String,
    subtitle: json['subtitle']! as String,
    target: StepTarget.parse(json['target']! as String),
    cta: json['cta']! as String,
    glyph: json['glyph']! as String,
    duration: json['duration'] as String?,
    tag: json['tag'] as String?,
  );

  final String id;
  final StepType type;
  final String title;
  final String subtitle;
  final StepTarget target;

  /// Label of the card's button, e.g. "Empezar".
  final String cta;

  /// Big low-opacity glyph behind the card.
  final String glyph;
  final String? duration;
  final String? tag;

  /// "5 min · Empezá acá", or null when the step has neither.
  String? get meta {
    final parts = [?duration, ?tag];
    return parts.isEmpty ? null : parts.join(' · ');
  }
}

/// An ordered path of steps. Lessons and practices interleave freely: there
/// are no sections, the list order is the numbering.
class LearningRoute {
  const LearningRoute({required this.id, required this.steps});

  factory LearningRoute.fromJson(Map<String, Object?> json) {
    final steps = [
      for (final step in json['steps']! as List<Object?>)
        RouteStep.fromJson(step! as Map<String, Object?>),
    ];
    if (steps.isEmpty) throw const FormatException('A route needs steps');
    final ids = steps.map((s) => s.id).toSet();
    if (ids.length != steps.length) {
      throw const FormatException('Route step ids must be unique');
    }
    return LearningRoute(id: json['id']! as String, steps: steps);
  }

  final String id;
  final List<RouteStep> steps;

  /// How a step is named in running text: lessons are numbered by their
  /// position among the lessons ("Lección 2 · Tenten y maru"), practices
  /// use their title.
  String displayTitle(RouteStep step) {
    if (step.type != StepType.lesson) return step.title;
    final number =
        steps.where((s) => s.type == StepType.lesson).toList().indexOf(step) +
        1;
    return 'Lección $number · ${step.title}';
  }
}
