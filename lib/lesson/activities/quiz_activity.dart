import 'package:flutter/material.dart';

import '../../models/syllabary.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_decorations.dart';
import '../../theme/app_text.dart';
import '../../widgets/lesson/activity_card.dart';
import '../../widgets/lesson/pop_in.dart';
import 'activity_scope.dart';

/// Pick the syllabary a word is written in. Gate: answered, right or wrong.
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
    required this.word,
    required this.reading,
    required this.onComplete,
  });

  factory QuizActivity.fromData(
    Map<String, Object?> data,
    ActivityScope scope,
  ) {
    Syllabary script(String name) => Syllabary.values.firstWhere(
      (s) => s.name == name,
      orElse: () => throw FormatException('Bad script "$name"'),
    );
    final options = data.strings('options').map(script).toList();
    final correct = script(data.string('correct'));
    if (!options.contains(correct)) {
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
      word: data.string('word'),
      reading: data.string('reading'),
      onComplete: scope.onComplete,
    );
  }

  final String eyebrow;
  final String question;
  final List<Syllabary> options;
  final Syllabary correct;
  final String feedbackCorrect;
  final String feedbackWrong;
  final String explanation;
  final String word;
  final String reading;
  final VoidCallback onComplete;

  @override
  State<QuizActivity> createState() => _QuizActivityState();
}

class _QuizActivityState extends State<QuizActivity> {
  Syllabary? _picked;

  void _pick(Syllabary option) {
    if (_picked != null) return;
    setState(() => _picked = option);
    widget.onComplete();
  }

  Color _colorOf(Syllabary option) {
    final picked = _picked;
    if (picked == null) return AppColors.white;
    if (option == widget.correct) return AppColors.practice;
    return option == picked ? AppColors.quizWrong : AppColors.white;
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
                    Text(
                      widget.explanation,
                      style: AppText.body(13, height: 1.4),
                    ),
                    Text(
                      widget.word,
                      style: AppText.kana(30).copyWith(height: 1.15),
                    ),
                    Text(
                      widget.reading,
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

  final Syllabary option;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: option.title,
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
                      option.title,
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
