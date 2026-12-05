import 'dart:async';

import 'package:flutter/material.dart';

import '../data/kana.dart';
import '../models/syllabary.dart';
import '../practice/practice_engine.dart';
import '../practice/practice_feedback_text.dart';
import '../practice/practice_round.dart';
import '../practice/practice_settings.dart';
import '../practice/practice_settings_store.dart';
import '../services/answer_feedback.dart';
import '../services/app_services.dart';
import '../services/audio_service.dart';
import '../services/ui_sound_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/practice/feedback_panel.dart';
import '../widgets/practice/option_tile.dart';
import '../widgets/practice/practice_header.dart';
import '../widgets/practice/prompt_card.dart';
import '../widgets/practice/result_view.dart';
import '../widgets/practice/settings_sheet.dart';

/// Reading or listening practice of one syllabary: one screen, two modes.
class KanaPracticeScreen extends StatefulWidget {
  const KanaPracticeScreen({
    super.key,
    required this.syllabary,
    required this.mode,
    this.audioService,
    this.uiSoundService,
    this.settings,
    this.engine,
  });

  final Syllabary syllabary;
  final PracticeMode mode;

  /// Default to the ones in [AppServices]; tests pass fakes.
  final AudioService? audioService;
  final UiSoundService? uiSoundService;

  /// Defaults to the store in [AppServices], shared with every screen.
  final PracticeSettingsStore? settings;

  /// Defaults to a random engine; tests pass a seeded one.
  final PracticeEngine? engine;

  @override
  State<KanaPracticeScreen> createState() => _KanaPracticeScreenState();
}

class _KanaPracticeScreenState extends State<KanaPracticeScreen> {
  // Resolved once in initState (looking services up in dispose is unsafe).
  late final AudioService _audio;
  late final PracticeSettingsStore _store;
  late final PracticeEngine _engine;
  late final AnswerFeedback _feedback;
  PracticeSettingsStore? _ownSettings;

  late PracticeRound _round;
  int? _selected;
  bool _showResult = false;

  /// What is sounding: `prompt`, `fb`, `option<i>` or `missed<i>`.
  String? _playing;

  bool get _listening => widget.mode == PracticeMode.listening;

  @override
  void initState() {
    super.initState();
    _audio = widget.audioService ?? AppServices.audioServiceOf(context);
    _store =
        widget.settings ??
        AppServices.practiceSettingsOf(context) ??
        (_ownSettings = PracticeSettingsStore());
    _engine = widget.engine ?? PracticeEngine();
    _feedback = AnswerFeedback(
      uiSounds: widget.uiSoundService ?? AppServices.uiSoundServiceOf(context),
      audio: _audio,
    );
    _round = _engine.buildRound(widget.syllabary, widget.mode, _store.settings);
    if (_listening) _scheduleAutoplay();
  }

  @override
  void dispose() {
    _autoplay?.cancel();
    _feedback.dispose();
    _ownSettings?.dispose();
    super.dispose();
  }

  // --- sound -------------------------------------------------------------

  /// Counts plays, so a sound that ends because another replaced it does not
  /// clear the ring of the new one (they can share a key: the prompt twice).
  int _playCount = 0;

  Future<void> _play(String key, Kana kana) async {
    final mine = ++_playCount;
    setState(() => _playing = key);
    await _audio.play(kana.audioPath);
    if (mounted && _playCount == mine) setState(() => _playing = null);
  }

  /// The replay button: plays now and drops an autoplay still waiting, so the
  /// sound does not play twice.
  void _playPrompt() {
    _autoplay?.cancel();
    _autoplay = null;
    _play('prompt', _round.current.answer);
  }

  Timer? _autoplay;

  /// Plays the prompt of a new question after [UiSoundConfig.listeningAutoplayDelay].
  /// The pulse starts with the sound (in [_play]), not during the wait.
  void _scheduleAutoplay() {
    _autoplay?.cancel();
    _autoplay = Timer(UiSoundConfig.listeningAutoplayDelay, () {
      _autoplay = null;
      _play('prompt', _round.current.answer);
    });
  }

  /// Everything that leaves a question: the pending autoplay, the delayed
  /// pronunciation and any answer tone.
  void _stopPending() {
    _autoplay?.cancel();
    _autoplay = null;
    _feedback.stop();
  }

  // --- flow --------------------------------------------------------------

  /// Starts a question. Whatever the previous one left sounding is cut first,
  /// so no answer tone overlaps the autoplayed prompt.
  void _startQuestion() {
    _stopPending();
    setState(() {
      _selected = null;
      _playing = null;
    });
    if (_listening) _scheduleAutoplay();
  }

  void _select(int i) {
    if (_round.isSubmitted) return;
    setState(() => _selected = i);
    if (_round.settings.optionKindFor(widget.mode) ==
        PracticeOptionKind.audio) {
      _play('option$i', _round.current.options[i]);
    }
  }

  void _confirm() {
    final selected = _selected;
    if (selected == null || _round.isSubmitted) return;
    final correct = _round.submit(selected);
    _feedback.confirm(correct: correct, answer: _round.current.answer);
    setState(() {});
  }

  void _next() {
    if (_round.isFinished) {
      _stopPending();
      setState(() {
        _showResult = true;
        _playing = null;
      });
      return;
    }
    _round.advance();
    _startQuestion();
  }

  void _replayAnswer() {
    // The replay replaces the delayed pronunciation that may still be pending.
    _stopPending();
    _play('fb', _round.current.answer);
  }

  /// Every way of leaving a question for a new round ends up here, and
  /// [_startQuestion] cuts what the old question left sounding.
  void _begin(PracticeRound round) {
    _round = round;
    _showResult = false;
    _startQuestion();
  }

  void _retry() {
    _begin(_engine.retryRound(_round));
  }

  void _again() {
    _begin(_engine.buildRound(widget.syllabary, widget.mode, _store.settings));
  }

  void _apply(PracticeSettingsDraft draft) {
    draft.apply();
    _begin(_engine.buildRound(widget.syllabary, widget.mode, _store.settings));
  }

  void _openSettings() => showPracticeSettingsSheet(
    context,
    syllabary: widget.syllabary,
    mode: widget.mode,
    store: _store,
    onApply: _apply,
  );

  // --- build -------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.viewPaddingOf(context).bottom;
    final bottom = inset < 26 ? 26.0 : inset;
    return PopScope(
      // Fires as soon as the route starts to leave (back button, iOS swipe or
      // the close button), before `dispose`, which waits for the transition.
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _stopPending();
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: _showResult
              ? ResultView(
                  round: _round,
                  playingMissed: _playing?.startsWith('missed') ?? false
                      ? int.parse(_playing!.substring('missed'.length))
                      : null,
                  bottomPadding: bottom,
                  onClose: () => Navigator.of(context).maybePop(),
                  onPlayMissed: (i) => _play('missed$i', _round.missed[i]),
                  onRetry: _retry,
                  onAgain: _again,
                )
              : _question(bottom),
        ),
      ),
    );
  }

  Widget _question(double bottom) {
    final round = _round;
    final question = round.current;
    final kind = round.settings.optionKindFor(widget.mode);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
          child: Column(
            spacing: 12,
            children: [
              PracticeHeader(
                syllabary: widget.syllabary,
                mode: widget.mode,
                onClose: () => Navigator.of(context).maybePop(),
                onSettings: _openSettings,
              ),
              PracticeProgress(
                answered: round.answered,
                position: round.index + 1,
                total: round.total,
                correct: round.correctCount,
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14,
              children: [
                PromptCard(
                  mode: widget.mode,
                  kana: question.answer,
                  questionIndex: round.index,
                  playing: _playing == 'prompt',
                  onPlay: _playPrompt,
                ),
                _options(question, kind),
                if (kind == PracticeOptionKind.audio && !round.isSubmitted)
                  Center(
                    child: Text(
                      'Tocá cada opción para escucharla y elegila',
                      textAlign: TextAlign.center,
                      style: AppText.body(12, color: AppColors.muted),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (round.isSubmitted)
          FeedbackPanel(
            text: answerFeedbackText(
              mode: widget.mode,
              kind: kind,
              question: question,
              selected: _selected!,
            ),
            nextLabel: round.isFinished ? 'Ver resultado' : 'Siguiente',
            onNext: _next,
            onReplay: _replayAnswer,
            replaying: _playing == 'fb',
            bottomPadding: bottom,
          )
        else
          Padding(
            padding: EdgeInsets.fromLTRB(18, 14, 18, bottom),
            child: ConfirmButton(enabled: _selected != null, onTap: _confirm),
          ),
      ],
    );
  }

  Widget _options(PracticeQuestion question, PracticeOptionKind kind) {
    OptionState stateOf(int i) {
      if (_round.isSubmitted) {
        if (i == question.correctIndex) return OptionState.correct;
        if (i == _selected) return OptionState.wrong;
        return OptionState.idle;
      }
      return i == _selected ? OptionState.selected : OptionState.idle;
    }

    Widget tile(int i) => PracticeOptionTile(
      key: ValueKey('${_round.index}-$i'),
      kind: kind,
      kana: question.options[i],
      number: i + 1,
      state: stateOf(i),
      confirmed: _round.isSubmitted,
      playing: _playing == 'option$i',
      onTap: () => _select(i),
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Opciones',
      child: Column(
        spacing: 10,
        children: [
          for (final row in [
            [0, 1],
            [2, 3],
          ])
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [for (final i in row) Expanded(child: tile(i))],
              ),
            ),
        ],
      ),
    );
  }
}
