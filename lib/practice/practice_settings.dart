/// Which skill a round trains.
enum PracticeMode { reading, listening }

/// Order of the questions of a round.
enum PracticeOrder { seq, random }

/// What the options look like in reading mode.
enum ReadingOptions { romaji, audio }

/// What the options look like in listening mode.
enum ListeningOptions { kana, romaji }

/// How the options of a question are shown, whatever the mode.
enum PracticeOptionKind { romaji, kana, audio }

/// Questions per round. [all] means the whole pool.
enum QuestionCount {
  ten(10),
  twenty(20),
  all(null);

  const QuestionCount(this.limit);

  /// Null for [all].
  final int? limit;
}

/// What the learner can change in the practice settings sheet.
///
/// Immutable: the sheet edits a copy (see `PracticeSettingsDraft`).
class PracticeSettings {
  const PracticeSettings({
    this.order = PracticeOrder.random,
    this.readingOptions = ReadingOptions.romaji,
    this.listeningOptions = ListeningOptions.kana,
    this.includeTenten = false,
    this.includeMaru = false,
    this.questionCount = QuestionCount.ten,
  });

  final PracticeOrder order;
  final ReadingOptions readingOptions;
  final ListeningOptions listeningOptions;
  final bool includeTenten;
  final bool includeMaru;
  final QuestionCount questionCount;

  /// The option style for [mode].
  PracticeOptionKind optionKindFor(PracticeMode mode) => switch (mode) {
    PracticeMode.reading => switch (readingOptions) {
      ReadingOptions.romaji => PracticeOptionKind.romaji,
      ReadingOptions.audio => PracticeOptionKind.audio,
    },
    PracticeMode.listening => switch (listeningOptions) {
      ListeningOptions.kana => PracticeOptionKind.kana,
      ListeningOptions.romaji => PracticeOptionKind.romaji,
    },
  };

  PracticeSettings copyWith({
    PracticeOrder? order,
    ReadingOptions? readingOptions,
    ListeningOptions? listeningOptions,
    bool? includeTenten,
    bool? includeMaru,
    QuestionCount? questionCount,
  }) => PracticeSettings(
    order: order ?? this.order,
    readingOptions: readingOptions ?? this.readingOptions,
    listeningOptions: listeningOptions ?? this.listeningOptions,
    includeTenten: includeTenten ?? this.includeTenten,
    includeMaru: includeMaru ?? this.includeMaru,
    questionCount: questionCount ?? this.questionCount,
  );

  @override
  bool operator ==(Object other) =>
      other is PracticeSettings &&
      other.order == order &&
      other.readingOptions == readingOptions &&
      other.listeningOptions == listeningOptions &&
      other.includeTenten == includeTenten &&
      other.includeMaru == includeMaru &&
      other.questionCount == questionCount;

  @override
  int get hashCode => Object.hash(
    order,
    readingOptions,
    listeningOptions,
    includeTenten,
    includeMaru,
    questionCount,
  );
}
