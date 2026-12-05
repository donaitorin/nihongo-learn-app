import 'package:flutter/material.dart';

import '../../models/syllabary.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_decorations.dart';
import '../../theme/app_text.dart';
import '../../widgets/lesson/chat_bubbles.dart';
import '../../widgets/lesson/motion.dart';
import '../../widgets/lesson/pop_in.dart';
import 'activity_scope.dart';

class RevealWord {
  const RevealWord({
    required this.jp,
    required this.romaji,
    required this.es,
    required this.script,
    this.why,
    this.audio,
    this.mark,
  });

  factory RevealWord.fromJson(Map<String, Object?> json) => RevealWord(
    jp: json.string('jp'),
    romaji: json.string('romaji'),
    es: json.string('es'),
    script: Syllabary.values.firstWhere(
      (s) => s.name == json.string('script'),
      orElse: () => throw FormatException('Bad script in "${json['jp']}"'),
    ),
    why: json['why'] as String?,
    audio: json['audio'] as String?,
    mark: json['mark'] as String?,
  );

  final String jp;
  final String romaji;
  final String es;
  final Syllabary script;

  /// Why the word is in this script. Optional: Lesson 2 shows the mark instead.
  final String? why;

  /// Path of the pronunciation relative to `assets/`; null when there is none.
  final String? audio;

  /// Optional note on the mark the word shows, e.g. "ご = こ + ゛".
  final String? mark;
}

/// Cards that flip to show reading, meaning, script and reason.
/// Gate: every card opened.
class WordRevealActivity extends StatefulWidget {
  const WordRevealActivity({
    super.key,
    required this.words,
    required this.onComplete,
    this.onPlayAudio,
  });

  factory WordRevealActivity.fromData(
    Map<String, Object?> data,
    ActivityScope scope,
  ) => WordRevealActivity(
    words: [
      for (final w in data['words']! as List<Object?>)
        RevealWord.fromJson(w! as Map<String, Object?>),
    ],
    onComplete: scope.onComplete,
    onPlayAudio: scope.onPlayAudio,
  );

  final List<RevealWord> words;
  final VoidCallback onComplete;
  final ValueChanged<String>? onPlayAudio;

  @override
  State<WordRevealActivity> createState() => _WordRevealActivityState();
}

class _WordRevealActivityState extends State<WordRevealActivity> {
  final _open = <int>{};

  void _tap(int i) {
    final audio = widget.words[i].audio;
    if (audio != null) widget.onPlayAudio?.call(audio);
    if (_open.contains(i)) return;
    setState(() => _open.add(i));
    if (_open.length == widget.words.length) widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    final words = widget.words;
    return PopIn(
      child: Padding(
        padding: const EdgeInsets.only(left: chatIndent),
        child: Column(
          spacing: 8,
          children: [
            for (var row = 0; row < words.length; row += 2)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    for (var i = row; i < row + 2; i++)
                      Expanded(
                        child: i < words.length
                            ? _WordCard(
                                word: words[i],
                                open: _open.contains(i),
                                onTap: () => _tap(i),
                              )
                            : const SizedBox.shrink(),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _WordCard extends StatelessWidget {
  const _WordCard({
    required this.word,
    required this.open,
    required this.onTap,
  });

  final RevealWord word;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      excludeSemantics: true,
      onTap: onTap,
      hint: word.audio == null ? null : 'Tocá para escuchar',
      label: open
          ? [
              word.jp,
              word.romaji,
              word.es,
              word.script.title,
              ?word.mark,
            ].join(', ')
          : '${word.jp}, tocá para ver',
      child: Container(
        constraints: const BoxConstraints(minHeight: 104),
        decoration: AppDecorations.card(
          color: open ? word.script.color : AppColors.white,
          radius: AppRadii.bubble,
          shadows: AppDecorations.hardShadowTiny,
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                if (open && word.audio != null)
                  const Positioned(
                    right: 6,
                    top: 6,
                    // Decorative: the "Tocá para escuchar" hint covers it.
                    child: ExcludeSemantics(
                      child: Icon(
                        Icons.volume_up_rounded,
                        size: 16,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 4,
                    children: [
                      Text(
                        word.jp,
                        textAlign: TextAlign.center,
                        style: AppText.kana(26).copyWith(height: 1.1),
                      ),
                      if (open)
                        _FlipIn(
                          duration: motionDuration(context, 450),
                          child: _Details(word: word),
                        )
                      else
                        Text(
                          'Tocá',
                          style: AppText.body(
                            12,
                            weight: FontWeight.w800,
                            color: AppColors.muted,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.word});

  final RevealWord word;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 3,
      children: [
        Text(
          '${word.romaji} · ${word.es}',
          textAlign: TextAlign.center,
          style: AppText.body(12, weight: FontWeight.w800),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.ink,
            borderRadius: BorderRadius.circular(AppRadii.pill),
          ),
          child: Text(
            word.script.title,
            style: AppText.body(
              11,
              weight: FontWeight.w800,
              color: AppColors.white,
            ),
          ),
        ),
        if (word.why != null)
          Text(word.why!, textAlign: TextAlign.center, style: AppText.body(11)),
        if (word.mark != null)
          Text(
            word.mark!,
            textAlign: TextAlign.center,
            style: AppText.kana(14),
          ),
      ],
    );
  }
}

class _FlipIn extends StatelessWidget {
  const _FlipIn({required this.child, required this.duration});

  final Widget child;
  final Duration duration;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: duration,
    curve: Curves.easeOut,
    builder: (context, t, child) => Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.0015)
        ..rotateX((1 - t) * 1.5708),
      child: child,
    ),
    child: child,
  );
}
