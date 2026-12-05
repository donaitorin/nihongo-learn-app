import 'dart:async';

import 'package:flutter/material.dart';

import '../lesson/activities/activity_registry.dart';
import '../lesson/activities/activity_scope.dart';
import '../lesson/lesson_controller.dart';
import '../models/lesson.dart';
import '../models/route_step.dart';
import '../navigation/next_step.dart';
import '../navigation/step_navigation.dart';
import '../services/app_services.dart';
import '../services/audio_service.dart';
import '../services/ui_sound_service.dart';
import '../services/content_loader.dart';
import '../widgets/lesson/chat_bubbles.dart';
import '../widgets/lesson/lesson_footer.dart';
import '../widgets/lesson/lesson_header.dart';
import '../widgets/lesson/motion.dart';
import '../widgets/load_error.dart';

/// Plays a lesson script as a chat with the guide.
class LessonScreen extends StatefulWidget {
  const LessonScreen({
    super.key,
    required this.lessonId,
    this.contentLoader,
    this.audioService,
    this.uiSoundService,
  });

  final String lessonId;

  /// Defaults to the one in [AppServices]; tests pass their own.
  final ContentLoader? contentLoader;

  /// Defaults to [AudioService.instance]; tests pass a fake.
  final AudioService? audioService;

  /// Defaults to the one in [AppServices]; tests pass a fake.
  final UiSoundService? uiSoundService;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  late final AudioService _audio =
      widget.audioService ?? AppServices.audioServiceOf(context);
  late final UiSoundService _uiSounds =
      widget.uiSoundService ?? AppServices.uiSoundServiceOf(context);
  LessonController? _controller;
  NextStep _nextStep = const NextStep.backToRoute();
  bool _failed = false;
  final _scroll = ScrollController();
  Timer? _lateScroll;

  @override
  void initState() {
    super.initState();
    final loader = widget.contentLoader ?? AppServices.contentLoaderOf(context);
    // The route tells the summary card what comes next.
    Future.wait([loader.loadLesson(widget.lessonId), loader.loadKanaRoute()])
        .then((loaded) {
          if (!mounted) return;
          final lesson = loaded[0] as Lesson;
          _nextStep = NextStep.after(loaded[1] as LearningRoute, lesson.id);
          setState(() {
            _controller = LessonController(
              lesson,
              onMessageReceived: () => _uiSounds.playMessageReceived(),
              onMessageSent: () => _uiSounds.playMessageSent(),
            )..addListener(_onChange);
          });
        })
        .catchError((Object error) {
          debugPrint('LessonScreen: $error');
          if (mounted) setState(() => _failed = true);
        });
  }

  @override
  void dispose() {
    _lateScroll?.cancel();
    _controller?.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onChange() {
    // Activities grow after the notification (cards pop in, feedback shows),
    // so scroll once now and once more when they have settled.
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToEnd());
    _lateScroll?.cancel();
    _lateScroll = Timer(const Duration(milliseconds: 500), _scrollToEnd);
  }

  void _scrollToEnd() {
    if (!mounted || !_scroll.hasClients) return;
    final end = _scroll.position.maxScrollExtent;
    if (reducedMotionOf(context)) {
      _scroll.jumpTo(end);
    } else {
      _scroll.animateTo(
        end,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: _failed
            ? const LoadError()
            : controller == null
            ? const SizedBox.shrink()
            : _LessonView(
                controller: controller,
                scroll: _scroll,
                audio: _audio,
                nextStep: _nextStep,
              ),
      ),
    );
  }
}

class _LessonView extends StatefulWidget {
  const _LessonView({
    required this.controller,
    required this.scroll,
    required this.audio,
    required this.nextStep,
  });

  final LessonController controller;
  final ScrollController scroll;
  final AudioService audio;
  final NextStep nextStep;

  @override
  State<_LessonView> createState() => _LessonViewState();
}

class _LessonViewState extends State<_LessonView> {
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    widget.controller.reducedMotion = reducedMotionOf(context);
    if (!_started) {
      _started = true;
      widget.controller.start();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final lesson = controller.lesson;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Column(
        children: [
          LessonHeader(
            guideName: lesson.guide.name,
            guideGlyph: lesson.guide.glyph,
            subtitle: 'Lección ${lesson.number} · ${lesson.title}',
            segmentCount: lesson.beats.length,
            currentSegment: controller.beat,
            isSegmentDone: controller.segmentDone,
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: widget.scroll,
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
              child: _Chat(
                controller: controller,
                audio: widget.audio,
                nextStep: widget.nextStep,
              ),
            ),
          ),
          LessonFooter(
            state: _footerState(controller),
            typingLabel: '${lesson.guide.name} está escribiendo…',
            hint: controller.currentBeat.hint,
            chip: controller.currentBeat.chip,
            onChipTap: controller.reply,
          ),
        ],
      ),
    );
  }

  FooterState? _footerState(LessonController c) {
    if (!c.caughtUp) return FooterState.typing;
    if (c.showHint) return FooterState.hint;
    if (c.showChip) return FooterState.chip;
    return null;
  }
}

class _Chat extends StatelessWidget {
  const _Chat({
    required this.controller,
    required this.audio,
    required this.nextStep,
  });

  final LessonController controller;
  final AudioService audio;
  final NextStep nextStep;

  @override
  Widget build(BuildContext context) {
    final guide = controller.lesson.guide;
    final visible = controller.visibleItems;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        for (final (i, item) in visible.indexed)
          KeyedSubtree(
            key: ValueKey('${controller.restarts}-$i'),
            child: _item(context, item, i, visible, guide),
          ),
        if (controller.isTyping)
          TypingIndicator(
            avatarGlyph: guide.glyph,
            semanticsLabel: '${guide.name} está escribiendo',
          ),
      ],
    );
  }

  Widget _item(
    BuildContext context,
    ChatItem item,
    int index,
    List<ChatItem> visible,
    Guide guide,
  ) {
    if (item.sender == ChatSender.user) return UserBubble(text: item.text!);
    switch (item.message!) {
      case TextMessage(:final text):
        final previous = index > 0 ? visible[index - 1] : null;
        return GuideBubble(
          text: text,
          avatarGlyph: guide.glyph,
          showAvatar: !(previous?.isGuideText ?? false),
        );
      case ActivityMessage(:final activity, :final data):
        final build = activityBuilders[activity];
        if (build == null) {
          throw FormatException('Unknown activity "$activity"');
        }
        return build(
          data,
          ActivityScope(
            onComplete: () => controller.completeGate(item.beat),
            // Replacing keeps the stack at Home → route → destination, so
            // back from the destination returns to the route.
            onOpenTarget: (target) =>
                openStepTarget(context, target, replace: true),
            onBackToRoute: () => Navigator.of(context).maybePop(),
            nextStep: nextStep,
            onRestart: controller.restart,
            onPlayKana: (kana) => audio.play(kana.audioPath),
            onPlayAudio: audio.play,
          ),
        );
    }
  }
}
