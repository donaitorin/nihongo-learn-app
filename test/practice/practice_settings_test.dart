import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nihongo_learn_app/app.dart';
import 'package:nihongo_learn_app/practice/practice_settings.dart';
import 'package:nihongo_learn_app/practice/practice_settings_store.dart';
import 'package:nihongo_learn_app/services/app_services.dart';

import '../support/fake_audio_service.dart';
import '../support/fake_ui_sound_service.dart';

void main() {
  test('draft edits do not touch the store until applied', () {
    final store = PracticeSettingsStore();
    var notified = 0;
    store.addListener(() => notified++);
    final draft = store.draft();
    draft.edit(
      (s) => s.copyWith(includeTenten: true, order: PracticeOrder.seq),
    );
    expect(draft.settings.includeTenten, isTrue);
    expect(store.settings, const PracticeSettings());
    expect(notified, 0);

    draft.apply();
    expect(store.settings.includeTenten, isTrue);
    expect(store.settings.order, PracticeOrder.seq);
    expect(notified, 1);
  });

  test('closing the sheet discards the draft', () {
    final store = PracticeSettingsStore();
    final draft = store.draft();
    draft.edit((s) => s.copyWith(questionCount: QuestionCount.all));
    draft.dispose();
    expect(store.settings.questionCount, QuestionCount.ten);
    expect(store.draft().settings.questionCount, QuestionCount.ten);
  });

  test('applying always notifies, so the round restarts', () {
    final store = PracticeSettingsStore();
    var notified = 0;
    store.addListener(() => notified++);
    store.draft().apply();
    expect(notified, 1);
  });

  test('each mode keeps its own option style', () {
    final store = PracticeSettingsStore();
    final draft = store.draft()
      ..edit((s) => s.copyWith(readingOptions: ReadingOptions.audio));
    draft.apply();
    expect(
      store.settings.optionKindFor(PracticeMode.reading),
      PracticeOptionKind.audio,
    );
    expect(
      store.settings.optionKindFor(PracticeMode.listening),
      PracticeOptionKind.kana,
    );
  });

  testWidgets('one store is shared by every screen of the app', (tester) async {
    PracticeSettingsStore? seenA;
    PracticeSettingsStore? seenB;
    await tester.pumpWidget(
      NihongoApp(
        audioService: FakeAudioService(),
        uiSoundService: FakeUiSoundService(),
      ),
    );
    final ctx = tester.element(find.byType(MaterialApp));
    seenA = AppServices.practiceSettingsOf(ctx);
    seenB = AppServices.practiceSettingsOf(
      tester.element(find.byType(Scaffold).first),
    );
    expect(seenA, isNotNull);
    expect(seenA, same(seenB));
    seenA!.apply(const PracticeSettings(includeMaru: true));
    expect(seenB!.settings.includeMaru, isTrue);
  });

  testWidgets('a store passed to the app is the one shared', (tester) async {
    final store = PracticeSettingsStore();
    await tester.pumpWidget(
      NihongoApp(
        audioService: FakeAudioService(),
        uiSoundService: FakeUiSoundService(),
        practiceSettings: store,
      ),
    );
    expect(
      AppServices.practiceSettingsOf(
        tester.element(find.byType(Scaffold).first),
      ),
      same(store),
    );
  });
}
