import 'package:flutter/material.dart';

import '../../models/syllabary.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_decorations.dart';
import '../../theme/app_text.dart';
import '../../widgets/lesson/activity_card.dart';
import '../../widgets/lesson/pop_in.dart';
import 'activity_scope.dart';

/// One answer of the quiz: its id, label and the glyph shown on the right.
class QuizOption {
  const QuizOption({
    required this.id,
    required this.label,
    required this.glyph,
  });

  final String id;
  final String label;
  final String glyph;
}

/// Multiple choice with one right answer. Options are either a script name
/// (`"hiragana"`, label and glyph come from the syllabary) or an object
/// `{id, label, glyph}`. Gate: answered, right or wrong.
class QuizActivity extends StatefulWidget {
  const QuizActivity({
    super.key,
    required this.eyebrow,
    required this.question,
    required this.options,
    required this.correct,
    required this.feedbackCorrect,
    required this.feedbackWrong,
    required this.explanation,
    required this.onComplete,
    this.formula,
    this.word,
    this.reading,
  });

  factory QuizActivity.fromData(
    Map<String, Object?> data,
    ActivityScope scope,
  ) {
    final options = [
      for (final o in data['options']! as List<Object?>) _option(o!),
    ];
    final correct = data.string('correct');
    if (!options.any((o) => o.id == correct)) {
      throw const FormatException('The correct answer is not an option');
    }
    return QuizActivity(
      eyebrow: data.string('eyebrow'),
      question: data.string('question'),
      options: options,
      correct: correct,
      feedbackCorrect: data.string('feedbackCorrect'),
      feedbackWrong: data.string('feedbackWrong'),
      explanation: data.string('explanation'),
      formula: data['formula'] as String?,
      word: data['word'] as String?,
      reading: data['reading'] as String?,
      onComplete: scope.onComplete,
    );
  }

  static QuizOption _option(Object raw) {
    if (raw is Map<String, Object?>) {
      return QuizOption(
        id: raw.string('id'),
        label: raw.string('label'),
        glyph: raw.string('glyph'),
      );
    }
    final name = raw as String;
    final script = Syllabary.values.firstWhere(
      (s) => s.name == name,
      orElse: () => throw FormatException('Bad script "$name"'),
    );
    return QuizOption(id: name, label: script.title, glyph: script.glyph);
  }

  final String eyebrow;
  final String question;
  final List<QuizOption> options;

  /// Id of the right option.
  final String correct;
  final String feedbackCorrect;
  final String feedbackWrong;
  final String explanation;

  /// Optional line shown before the explanation, e.g. "ひ + ゜ = ぴ".
  final String? formula;

  /// Optional example shown after the explanation, with its [reading].
  final String? word;
  final String? reading;
  final VoidCallback onComplete;

  @override
  State<QuizActivity> createState() => _QuizActivityState();
}

class _QuizActivityState extends State<QuizActivity> {
  String? _picked;

  void _pick(QuizOption option) {
    if (_picked != null) return;
    setState(() => _picked = option.id);
    widget.onComplete();
  }

  Color _colorOf(QuizOption option) {
    final picked = _picked;
    if (picked == null) return AppColors.white;
    if (option.id == widget.correct) return AppColors.practice;
    return option.id == picked ? AppColors.quizWrong : AppColors.white;
  }

  @override
  Widget build(BuildContext context) {
    final picked = _picked;
    return ActivityCard(
      color: AppColors.kana,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Text(widget.eyebrow, style: AppText.eyebrow(color: AppColors.ink)),
          Text(widget.question, style: AppText.display(19, height: 1.2)),
          for (final option in widget.options)
            _OptionButton(
              option: option,
              color: _colorOf(option),
              onTap: () => _pick(option),
            ),
          if (picked != null)
            PopIn(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: AppDecorations.card(
                  color: AppColors.white,
                  radius: AppRadii.box,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      picked == widget.correct
                          ? widget.feedbackCorrect
                          : widget.feedbackWrong,
                      style: AppText.body(15, weight: FontWeight.w800),
                    ),
                    if (widget.formula != null)
                      Text(
                        widget.formula!,
                        style: AppText.kana(24).copyWith(height: 1.2),
                      ),
                    Text(
                      widget.explanation,
                      style: AppText.body(13, height: 1.4),
                    ),
                    if (widget.word != null)
                      Text(
                        widget.word!,
                        style: AppText.kana(30).copyWith(height: 1.15),
                      ),
                    if (widget.reading != null)
                      Text(
                        widget.reading!,
                        style: AppText.body(12, weight: FontWeight.w800),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _OptionButton extends StatelessWidget {
  const _OptionButton({
    required this.option,
    required this.color,
    required this.onTap,
  });

  final QuizOption option;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: option.label,
      excludeSemantics: true,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 50),
        decoration: AppDecorations.card(color: color, radius: AppRadii.box),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            // Centered: the minimum height would otherwise sit below the row.
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      option.label,
                      style: AppText.body(16, weight: FontWeight.w800),
                    ),
                    Text(option.glyph, style: AppText.kana(22)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
