import '../models/route_step.dart';

/// What a lesson's closing card offers after the last beat, derived from the
/// route so lessons never name their neighbours.
class NextStep {
  const NextStep({required this.label, this.line, this.target});

  /// The lesson is the last step of its route (or not in it): no "next" line,
  /// and the button goes back to the route screen.
  const NextStep.backToRoute()
    : this(label: backToRouteLabel, line: null, target: null);

  /// Resolves the step that follows the lesson [lessonId] in [route].
  factory NextStep.after(LearningRoute route, String lessonId) {
    final steps = route.steps;
    final index = steps.indexWhere(
      (s) => s.target.kind == StepTarget.lessonKind && s.target.id == lessonId,
    );
    if (index < 0 || index == steps.length - 1) {
      return const NextStep.backToRoute();
    }
    final next = steps[index + 1];
    return NextStep(
      label: switch (next.type) {
        StepType.lesson => nextLessonLabel,
        StepType.practice => practiceLabel,
      },
      line: '$nextLinePrefix ${route.displayTitle(next)}',
      target: next.target.raw,
    );
  }

  // The only place these strings live.
  static const nextLinePrefix = 'Siguiente en tu ruta:';
  static const nextLessonLabel = 'Siguiente lección';
  static const practiceLabel = 'Ir a practicar';
  static const backToRouteLabel = 'Volver a la ruta';

  /// "Siguiente en tu ruta: Práctica de kana", or null for the last step.
  final String? line;

  /// Text of the primary button.
  final String label;

  /// `kind:id` of the next step; null means "back to the route screen".
  final String? target;
}
