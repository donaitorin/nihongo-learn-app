# Practice quiz screens (Reading and Listening)

Source of truth: `docs/design/mockups/2026-12-05-kana-practice-quiz/` (`Kana.dc.html`, `PracticaLectura.dc.html`;
the other `Practica*.dc.html` are the same code with another mode or initial state). Engine and rules:
[ADR 0004](../decisions/0004-practice-quiz-engine.md).

## Kana menu
`KanaMenuScreen`: each syllabary card is not tappable. It has a glyph box, names, description and three action
buttons in a row (min height 70): **Tabla** (grid icon, table), **Lectura** (eye, reading practice),
**Escucha** (headphones, listening practice). Semantics: "Ver la tabla de hiragana", "Practicar lectura de
hiragana", "Practicar escucha de hiragana" (same for katakana). Subtitle: "Elegí un silabario y cómo querés
practicarlo".

## One screen, two modes
`KanaPracticeScreen(syllabary, mode)`. Widgets are in `lib/widgets/practice/`.
| Zone | Widget | Notes |
|---|---|---|
| Header | `PracticeHeader` | Close ("Salir de la práctica"), kicker PRÁCTICA DE LECTURA / ESCUCHA, syllabary title, settings ("Ajustes de práctica"). |
| Progress | `PracticeProgress` | Bar (label "Progreso de la ronda", value "n de total"), "n / total", chip "Correctas: n". |
| Prompt | `PromptCard` | Reading: the kana in Klee One 150 and "¿CÓMO SE LEE?". Listening: 124px play button, "Tocá para escuchar otra vez", "¿QUÉ ESCUCHASTE?". |
| Options | `PracticeOptionTile` | 2×2, radio semantics. Romaji (M PLUS Rounded 28), kana (Klee One 42) or audio ("Opción N" + speaker). |
| Bottom | `ConfirmButton` / `FeedbackPanel` | "Elegí una opción" (dashed, disabled) → "Confirmar"; then the feedback panel. |
| Sheet | `showPracticeSettingsSheet` | Draft editing; see below. |
| End | `ResultView` | Score card, "PARA REPASAR", "Repasar errores (N)", "Otra ronda", "Volver a Kana". |

### Options
- Selected: yellow, pressed (down 4px, no shadow). After confirm: the right one is mint with a check badge and a
  bump; a wrong pick is coral with an X badge and a shake.
- Audio options: tapping plays and selects; after confirm each reveals its romaji. Hint "Tocá cada opción para
  escucharla y elegila".
- Semantics label: the option, plus ", seleccionada", ", correcta" or ", tu respuesta, incorrecta". A kana option
  is read as the bare kana: its romaji would give away a listening question.

### Feedback texts (`practice_feedback_text.dart`)
| Mode | Line | Sub-line (only when wrong) |
|---|---|---|
| Reading | "か se lee «ka»." | "Elegiste «ra»." / audio options: "La correcta era la opción N." |
| Listening | "Era «ka»: か." | "Elegiste き (ki)." with kana options, "Elegiste «ki»." with romaji |
Title: "¡Bien!" (mint) or "Casi." (coral). Verdict of the round: "¡Excelente!" at 90% or more, "¡Muy bien!" at 70%
or more, otherwise "¡Seguí practicando!".

### Sounds
Confirm plays the tone, then the answer's pronunciation after `answerPronunciationDelay` (500 ms, provisional).
Every way out of a question cuts the pending pronunciation, any tone and a waiting autoplay (see ADR 0004).
The listening prompt autoplays `UiSoundConfig.listeningAutoplayDelay` (700 ms) after a new question appears
(entering, Siguiente, Repasar errores, Otra ronda, Aplicar), so the learner is looking at the question first.
The delay is audio pacing: reduced motion does not shorten it. The replay button plays at once and drops a
waiting autoplay, so the sound never plays twice. The button pulses from when the sound starts, not during the
wait. Reading mode has no autoplay. The ring of a sounding option, of the
replay button and of a missed-kana tile follows the real length of the sound.

### Settings sheet
Sections: ORDEN DE LOS KANA, OPCIONES DE RESPUESTA (Romaji/Audio in reading, Kana/Romaji in listening),
INCLUIR ADEMÁS DE LOS BÁSICOS (the tables' `MarkToggleButton`, spoken as "Tenten, incluido / no incluido"),
"N kana en juego", PREGUNTAS POR RONDA (10, 20, Todas), the note "Al aplicar, la ronda empieza de nuevo." and
"Aplicar". Controls use the shared `SegmentedControl`. Closing (button, barrier or drag) discards the draft.

## Motion and accessibility
- With `disableAnimations`: no slide of the feedback panel or the sheet, no shake, bump, pop-in or pulse (the
  playing button gets a still accent ring). Sounds and behavior are the same.
- Targets ≥ 44; option tiles and result tiles grow with the text scale (min height), kana glyphs keep a fixed
  size. Tested at 390, 430 and 440 px, 1.0× and 1.3×, with a 48px bottom inset.
- The bottom button, feedback panel and result buttons add the system bottom inset (at least 26) so they clear
  the Android navigation bar.
