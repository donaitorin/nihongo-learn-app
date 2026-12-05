import '../models/syllabary.dart';

/// Asset key (relative to `assets/`, as `AssetSource` expects) of the folder
/// with the pronunciation files. One flat folder, named by romaji id: `ka.mp3`.
const kanaAudioDir = 'audio/kana';

/// The two marks that change a base kana into another sound.
///
/// Colors live in the theme layer (`kana_mark_style.dart`), not here.
enum KanaMark {
  none(title: 'Sin marca', glyph: ''),
  tenten(title: 'Tenten', glyph: '゛'),
  maru(title: 'Maru', glyph: '゜');

  const KanaMark({required this.title, required this.glyph});

  /// Name shown to the learner.
  final String title;

  /// The mark itself (゛ or ゜); empty for [none].
  final String glyph;

  /// Resolves the id used in lesson JSON (`tenten`, `maru`).
  static KanaMark parse(String name) => values.firstWhere(
    (m) => m.name == name,
    orElse: () => throw FormatException('Unknown mark "$name"'),
  );
}

class Kana {
  const Kana({
    required this.char,
    required this.romaji,
    required this.audioPath,
    this.mark = KanaMark.none,
    this.base,
  });

  final String char;

  /// Hepburn reading. Not unique among marked kana: じ/ぢ are `ji`, ず/づ are
  /// `zu`. Look marked kana up by position or by base + mark instead.
  final String romaji;
  final String audioPath;

  /// The mark this kana carries, [KanaMark.none] for the gojūon.
  final KanaMark mark;

  /// The unmarked kana this one comes from (か for が), null for the gojūon.
  final Kana? base;

  /// Spoken label for screen readers, e.g. "あ, a".
  String get semanticsLabel => '$char, $romaji';
}

/// Number of columns of the gojūon table.
const kanaTableColumns = 5;

// Hepburn romaji, hiragana, katakana, in gojūon order, 5 slots per row.
// `null` marks the empty slots of the ya, wa and n rows.
const _gojuon = <(String, String, String)?>[
  ('a', 'あ', 'ア'),
  ('i', 'い', 'イ'),
  ('u', 'う', 'ウ'),
  ('e', 'え', 'エ'),
  ('o', 'お', 'オ'),
  ('ka', 'か', 'カ'),
  ('ki', 'き', 'キ'),
  ('ku', 'く', 'ク'),
  ('ke', 'け', 'ケ'),
  ('ko', 'こ', 'コ'),
  ('sa', 'さ', 'サ'),
  ('shi', 'し', 'シ'),
  ('su', 'す', 'ス'),
  ('se', 'せ', 'セ'),
  ('so', 'そ', 'ソ'),
  ('ta', 'た', 'タ'),
  ('chi', 'ち', 'チ'),
  ('tsu', 'つ', 'ツ'),
  ('te', 'て', 'テ'),
  ('to', 'と', 'ト'),
  ('na', 'な', 'ナ'),
  ('ni', 'に', 'ニ'),
  ('nu', 'ぬ', 'ヌ'),
  ('ne', 'ね', 'ネ'),
  ('no', 'の', 'ノ'),
  ('ha', 'は', 'ハ'),
  ('hi', 'ひ', 'ヒ'),
  ('fu', 'ふ', 'フ'),
  ('he', 'へ', 'ヘ'),
  ('ho', 'ほ', 'ホ'),
  ('ma', 'ま', 'マ'),
  ('mi', 'み', 'ミ'),
  ('mu', 'む', 'ム'),
  ('me', 'め', 'メ'),
  ('mo', 'も', 'モ'),
  ('ya', 'や', 'ヤ'),
  null,
  ('yu', 'ゆ', 'ユ'),
  null,
  ('yo', 'よ', 'ヨ'),
  ('ra', 'ら', 'ラ'),
  ('ri', 'り', 'リ'),
  ('ru', 'る', 'ル'),
  ('re', 'れ', 'レ'),
  ('ro', 'ろ', 'ロ'),
  ('wa', 'わ', 'ワ'),
  null,
  null,
  null,
  ('wo', 'を', 'ヲ'),
  ('n', 'ん', 'ン'),
  null,
  null,
  null,
  null,
];

// Hiragana and katakana share one recording per sound. を/ヲ has no file of
// its own because it sounds exactly like お/オ.
const _audioIdOverrides = {'wo': 'o'};

String _audioPathFor(String romaji) =>
    '$kanaAudioDir/${_audioIdOverrides[romaji] ?? romaji}.mp3';

List<Kana?> _buildTable(String Function((String, String, String)) charOf) =>
    List.unmodifiable([
      for (final entry in _gojuon)
        if (entry == null)
          null
        else
          Kana(
            char: charOf(entry),
            romaji: entry.$1,
            audioPath: _audioPathFor(entry.$1),
          ),
    ]);

final List<Kana?> hiraganaTable = _buildTable((e) => e.$2);
final List<Kana?> katakanaTable = _buildTable((e) => e.$3);

// Romaji, hiragana, katakana, audio id and the base kana's romaji, for the
// 25 marked kana: rows g, z, d, b (tenten) and p (maru), 5 per row in vowel
// order. ぢ and づ have no audio of their own: they sound like じ and ず.
const _marked = <(String, String, String, String, String)>[
  ('ga', 'が', 'ガ', 'ga', 'ka'),
  ('gi', 'ぎ', 'ギ', 'gi', 'ki'),
  ('gu', 'ぐ', 'グ', 'gu', 'ku'),
  ('ge', 'げ', 'ゲ', 'ge', 'ke'),
  ('go', 'ご', 'ゴ', 'go', 'ko'),
  ('za', 'ざ', 'ザ', 'za', 'sa'),
  ('ji', 'じ', 'ジ', 'ji', 'shi'),
  ('zu', 'ず', 'ズ', 'zu', 'su'),
  ('ze', 'ぜ', 'ゼ', 'ze', 'se'),
  ('zo', 'ぞ', 'ゾ', 'zo', 'so'),
  ('da', 'だ', 'ダ', 'da', 'ta'),
  ('ji', 'ぢ', 'ヂ', 'ji', 'chi'),
  ('zu', 'づ', 'ヅ', 'zu', 'tsu'),
  ('de', 'で', 'デ', 'de', 'te'),
  ('do', 'ど', 'ド', 'do', 'to'),
  ('ba', 'ば', 'バ', 'ba', 'ha'),
  ('bi', 'び', 'ビ', 'bi', 'hi'),
  ('bu', 'ぶ', 'ブ', 'bu', 'fu'),
  ('be', 'べ', 'ベ', 'be', 'he'),
  ('bo', 'ぼ', 'ボ', 'bo', 'ho'),
  ('pa', 'ぱ', 'パ', 'pa', 'ha'),
  ('pi', 'ぴ', 'ピ', 'pi', 'hi'),
  ('pu', 'ぷ', 'プ', 'pu', 'fu'),
  ('pe', 'ぺ', 'ペ', 'pe', 'he'),
  ('po', 'ぽ', 'ポ', 'po', 'ho'),
];

/// Rows g, z, d and b take tenten; the last row (p) takes maru.
KanaMark _markOfRow(int row) => row == 4 ? KanaMark.maru : KanaMark.tenten;

List<Kana> _buildMarked(
  List<Kana?> baseTable,
  String Function((String, String, String, String, String)) charOf,
) {
  Kana baseOf(String romaji) =>
      baseTable.firstWhere((k) => k?.romaji == romaji)!;
  return List.unmodifiable([
    for (final (i, e) in _marked.indexed)
      Kana(
        char: charOf(e),
        romaji: e.$1,
        audioPath: _audioPathFor(e.$4),
        mark: _markOfRow(i ~/ kanaTableColumns),
        base: baseOf(e.$5),
      ),
  ]);
}

/// The 25 marked kana, row by row (g, z, d, b, p), 5 per row in vowel order.
final List<Kana> hiraganaMarkedTable = _buildMarked(hiraganaTable, (e) => e.$2);
final List<Kana> katakanaMarkedTable = _buildMarked(katakanaTable, (e) => e.$3);

List<Kana> kanaMarkedTableFor(Syllabary syllabary) => switch (syllabary) {
  Syllabary.hiragana => hiraganaMarkedTable,
  Syllabary.katakana => katakanaMarkedTable,
};

List<Kana?> kanaTableFor(Syllabary syllabary) => switch (syllabary) {
  Syllabary.hiragana => hiraganaTable,
  Syllabary.katakana => katakanaTable,
};

const _vowelOrder = ['a', 'i', 'u', 'e', 'o'];

/// The kana whose Hepburn [romaji] is given (e.g. `shi`, `ga`), or null.
/// Marked kana come after the gojūon, so for the shared readings `ji` and `zu`
/// the first match is じ and ず.
Kana? kanaFor(Syllabary syllabary, String romaji) {
  for (final kana in kanaTableFor(syllabary)) {
    if (kana?.romaji == romaji) return kana;
  }
  for (final kana in kanaMarkedTableFor(syllabary)) {
    if (kana.romaji == romaji) return kana;
  }
  return null;
}

/// The kana a base kana becomes with [mark] (か + tenten → が), or null when
/// that combination does not exist (か + maru).
Kana? kanaWithMark(Syllabary syllabary, String baseRomaji, KanaMark mark) {
  for (final kana in kanaMarkedTableFor(syllabary)) {
    if (kana.mark == mark && kana.base?.romaji == baseRomaji) return kana;
  }
  return null;
}

/// The mark a consonant row carries (`g` → tenten, `p` → maru), or
/// [KanaMark.none] for plain rows such as `k`.
KanaMark markOfConsonant(String consonant) {
  final table = hiraganaMarkedTable;
  for (var row = 0; row * kanaTableColumns < table.length; row++) {
    final head = table[row * kanaTableColumns];
    if (head.romaji.substring(0, head.romaji.length - 1) == consonant) {
      return head.mark;
    }
  }
  return KanaMark.none;
}

/// The kana of a consonant row plus a vowel (e.g. `s` + `i` → し), or null when
/// the slot is empty. Looks the row up by position in the gojūon table, so
/// irregular readings (`si` → `shi`) still resolve.
Kana? kanaForSyllable(Syllabary syllabary, String consonant, String vowel) {
  final column = _vowelOrder.indexOf(vowel);
  if (column < 0) return null;
  return _syllableIn(kanaTableFor(syllabary), consonant, column) ??
      _syllableIn(kanaMarkedTableFor(syllabary), consonant, column);
}

Kana? _syllableIn(List<Kana?> table, String consonant, int column) {
  for (var row = 0; row * kanaTableColumns < table.length; row++) {
    final head = table[row * kanaTableColumns]?.romaji;
    // Only rows that start with an "a"-column syllable name a consonant.
    if (head == null || !head.endsWith('a')) continue;
    if (head.substring(0, head.length - 1) == consonant) {
      return table[row * kanaTableColumns + column];
    }
  }
  return null;
}

/// One row of a practice table: 5 slots (null for the empty ones) and the
/// mark its kana carry, [KanaMark.none] for the gojūon rows.
class KanaRow {
  const KanaRow({required this.cells, required this.mark});

  final List<Kana?> cells;
  final KanaMark mark;

  /// Stable id of the row, for keys: its first kana.
  String get id => cells.whereType<Kana>().first.char;
}

/// The rows of a practice table, in display order: every gojūon row, each one
/// followed by the marked rows made from it (が under か, ば and then ぱ under
/// は) when [tenten] or [maru] ask for them. Marked rows are placed by the
/// base kana they come from, so no row order lives outside this file.
List<KanaRow> kanaTableRows(
  Syllabary syllabary, {
  bool tenten = false,
  bool maru = false,
}) {
  final base = kanaTableFor(syllabary);
  final marked = kanaMarkedTableFor(syllabary);
  final rows = <KanaRow>[];
  for (var r = 0; r * kanaTableColumns < base.length; r++) {
    final cells = base.sublist(
      r * kanaTableColumns,
      (r + 1) * kanaTableColumns,
    );
    rows.add(KanaRow(cells: cells, mark: KanaMark.none));
    final head = cells.first!.romaji;
    for (var m = 0; m * kanaTableColumns < marked.length; m++) {
      final markedCells = marked.sublist(
        m * kanaTableColumns,
        (m + 1) * kanaTableColumns,
      );
      final mark = markedCells.first.mark;
      final wanted = mark == KanaMark.tenten ? tenten : maru;
      if (wanted && markedCells.first.base!.romaji == head) {
        rows.add(KanaRow(cells: markedCells, mark: mark));
      }
    }
  }
  return List.unmodifiable(rows);
}

/// Number of kana (non-empty slots) in [rows].
int kanaRowsCount(Iterable<KanaRow> rows) =>
    rows.fold(0, (sum, row) => sum + row.cells.whereType<Kana>().length);

/// A short sample of what [mark] adds, e.g. "が ざ だ ば" for tenten and
/// "ぱ ぴ ぷ ぺ ぽ" for maru, taken from the marked table.
String kanaMarkSample(Syllabary syllabary, KanaMark mark) {
  final marked = kanaMarkedTableFor(syllabary);
  final rows = [
    for (var r = 0; r * kanaTableColumns < marked.length; r++)
      marked.sublist(r * kanaTableColumns, (r + 1) * kanaTableColumns),
  ].where((row) => row.first.mark == mark);
  return mark == KanaMark.maru
      ? rows.first.map((k) => k.char).join(' ')
      : rows.map((row) => row.first.char).join(' ');
}
