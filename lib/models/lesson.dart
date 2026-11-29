/// The lesson guide. Name and glyph are placeholders.
// TODO(mascot): replace with the real mascot name and artwork.
class Guide {
  const Guide({required this.name, required this.glyph});

  factory Guide.fromJson(Map<String, Object?> json) =>
      Guide(name: json['name']! as String, glyph: json['glyph']! as String);

  final String name;
  final String glyph;
}

/// One thing the guide says: a text bubble or an interactive card.
sealed class LessonMessage {
  const LessonMessage();

  factory LessonMessage.fromJson(Map<String, Object?> json) =>
      switch (json['type']) {
        'text' => TextMessage(json['text']! as String),
        'activity' => ActivityMessage(
          activity: json['activity']! as String,
          data: (json['data'] as Map<String, Object?>?) ?? const {},
        ),
        final other => throw FormatException('Unknown message type "$other"'),
      };
}

class TextMessage extends LessonMessage {
  const TextMessage(this.text);

  final String text;
}

class ActivityMessage extends LessonMessage {
  const ActivityMessage({required this.activity, this.data = const {}});

  /// Id in the activity registry.
  final String activity;

  /// Content of the activity (kana, words, copy), read by its widget.
  final Map<String, Object?> data;
}

/// A step of the conversation.
///
/// [msgs] are shown first. When [gate] is set, the player waits until the
/// activity with that id (one of [msgs]) reports completion, then shows
/// [after] and finally the [chip], the user's reply that starts the next beat.
class Beat {
  const Beat({
    required this.msgs,
    this.gate,
    this.after = const [],
    this.hint,
    this.chip,
  });

  factory Beat.fromJson(Map<String, Object?> json) => Beat(
    msgs: _messages(json['msgs']),
    gate: json['gate'] as String?,
    after: _messages(json['after']),
    hint: json['hint'] as String?,
    chip: json['chip'] as String?,
  );

  static List<LessonMessage> _messages(Object? raw) => [
    for (final m in (raw as List<Object?>?) ?? const [])
      LessonMessage.fromJson(m! as Map<String, Object?>),
  ];

  final List<LessonMessage> msgs;
  final String? gate;
  final List<LessonMessage> after;
  final String? hint;
  final String? chip;
}

class Lesson {
  const Lesson({
    required this.id,
    required this.number,
    required this.title,
    required this.guide,
    required this.beats,
  });

  /// Throws [FormatException] when the script breaks the engine's contract.
  factory Lesson.fromJson(Map<String, Object?> json) {
    final beats = [
      for (final b in json['beats']! as List<Object?>)
        Beat.fromJson(b! as Map<String, Object?>),
    ];
    final lesson = Lesson(
      id: json['id']! as String,
      number: json['number']! as int,
      title: json['title']! as String,
      guide: Guide.fromJson(json['guide']! as Map<String, Object?>),
      beats: beats,
    );
    lesson._validate();
    return lesson;
  }

  final String id;
  final int number;
  final String title;
  final Guide guide;
  final List<Beat> beats;

  void _validate() {
    if (beats.isEmpty) throw FormatException('Lesson $id has no beats');
    for (var i = 0; i < beats.length; i++) {
      final beat = beats[i];
      final isLast = i == beats.length - 1;
      final gate = beat.gate;
      if (gate != null) {
        if (beat.hint == null || beat.hint!.isEmpty) {
          throw FormatException('Beat $i of $id has a gate but no hint');
        }
        final hasActivity = beat.msgs.any(
          (m) => m is ActivityMessage && m.activity == gate,
        );
        if (!hasActivity) {
          throw FormatException('Beat $i of $id: no "$gate" activity in msgs');
        }
      }
      final hasChip = beat.chip != null;
      if (isLast && hasChip) {
        throw FormatException('The last beat of $id must not have a chip');
      }
      if (!isLast && !hasChip) {
        throw FormatException('Beat $i of $id needs a chip to continue');
      }
    }
  }
}
