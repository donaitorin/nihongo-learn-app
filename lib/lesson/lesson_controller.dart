import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/lesson.dart';

/// Delays before each kind of message appears.
abstract final class LessonTiming {
  static const text = Duration(milliseconds: 1000);
  static const card = Duration(milliseconds: 650);
  static const reply = Duration(milliseconds: 120);
}

enum ChatSender { guide, user }

/// One row of the conversation, already flattened from the beats.
class ChatItem {
  const ChatItem.guide(this.message, {required this.beat})
    : sender = ChatSender.guide,
      text = null;

  const ChatItem.user(this.text, {required this.beat})
    : sender = ChatSender.user,
      message = null;

  final ChatSender sender;
  final int beat;

  /// Set for guide items.
  final LessonMessage? message;

  /// Set for user items.
  final String? text;

  bool get isGuideText => message is TextMessage;
}

/// Plays a [Lesson]: reveals messages one by one, holds at gates and moves
/// through the beats. It has no widgets, so it is tested with plain timers.
class LessonController extends ChangeNotifier {
  LessonController(this.lesson, {this.reducedMotion = false});

  final Lesson lesson;

  /// When true there are no delays: everything the current state allows is
  /// shown at once. Gates still apply.
  bool reducedMotion;

  int _beat = 0;
  int _shown = 0;
  int _restarts = 0;
  final _doneGates = <int>{};
  Timer? _timer;

  int get beat => _beat;

  /// Bumped by [restart] so the UI can rebuild activities from scratch.
  int get restarts => _restarts;

  int get shown => _shown;

  Beat get currentBeat => lesson.beats[_beat];

  bool _gateDone(int b) =>
      lesson.beats[b].gate == null || _doneGates.contains(b);

  bool get gateDone => _gateDone(_beat);

  /// Every message of the beats reached so far that the player may show now.
  List<ChatItem> get items {
    final out = <ChatItem>[];
    for (var b = 0; b <= _beat; b++) {
      final beat = lesson.beats[b];
      if (b > 0) out.add(ChatItem.user(lesson.beats[b - 1].chip!, beat: b));
      for (final m in beat.msgs) {
        out.add(ChatItem.guide(m, beat: b));
      }
      if (b < _beat || _gateDone(b)) {
        for (final m in beat.after) {
          out.add(ChatItem.guide(m, beat: b));
        }
      }
    }
    return out;
  }

  List<ChatItem> get visibleItems => items.take(_shown).toList();

  /// Everything available is on screen.
  bool get caughtUp => _shown >= items.length;

  /// The guide is about to say something: show the typing indicator.
  bool get isTyping {
    final all = items;
    return _shown < all.length && all[_shown].sender == ChatSender.guide;
  }

  bool get showHint => caughtUp && !gateDone;

  bool get showChip => caughtUp && gateDone && currentBeat.chip != null;

  /// 0-based index of the segment that is finished, for the progress bar.
  bool segmentDone(int i) => i < _beat || (i == _beat && caughtUp && gateDone);

  void start() => _tick();

  /// An activity of beat [b] reports that its gate is satisfied.
  void completeGate(int b) {
    if (b != _beat || lesson.beats[b].gate == null) return;
    if (!_doneGates.add(b)) return;
    notifyListeners();
    _tick();
  }

  /// The user taps the reply chip.
  void reply() {
    if (!showChip) return;
    _beat = (_beat + 1).clamp(0, lesson.beats.length - 1);
    notifyListeners();
    _tick();
  }

  void restart() {
    _timer?.cancel();
    _beat = 0;
    _shown = 0;
    _doneGates.clear();
    _restarts++;
    notifyListeners();
    _tick();
  }

  void _tick() {
    _timer?.cancel();
    final all = items;
    if (_shown >= all.length) return;
    if (reducedMotion) {
      _shown = all.length;
      notifyListeners();
      return;
    }
    final next = all[_shown];
    final delay = switch (next) {
      ChatItem(sender: ChatSender.user) => LessonTiming.reply,
      _ when next.isGuideText => LessonTiming.text,
      _ => LessonTiming.card,
    };
    _timer = Timer(delay, () {
      _shown++;
      notifyListeners();
      _tick();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
