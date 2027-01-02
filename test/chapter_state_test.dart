import 'package:flutter_test/flutter_test.dart';

import 'package:simbolos_nacionales_ult/blocs/chapter_bloc.dart';
import 'package:simbolos_nacionales_ult/models/chapter_model.dart';
import 'package:simbolos_nacionales_ult/models/quiz_model.dart';
import 'package:simbolos_nacionales_ult/utils/enum_types.dart';

/// Historical inversion: activated == 0 (false) means UNLOCKED.
ChapterModel _chapter(int id, {required bool unlocked}) => ChapterModel(
      chapterID: id,
      chapterName: 'Clase $id',
      activated: !unlocked,
    );

void main() {
  group('ChapterLoaded', () {
    final chapters = [
      _chapter(1, unlocked: true),
      _chapter(2, unlocked: true),
      _chapter(3, unlocked: false),
      _chapter(4, unlocked: false),
    ];
    final quizResults = {
      1: const QuizResult(chapterId: 1, passed: true, score: 4, attempts: 1),
      2: const QuizResult(chapterId: 2, passed: false, score: 2, attempts: 1),
    };
    final state = ChapterLoaded(chapters, quizResults);

    test('isUnlocked respects the activated inversion and id bounds', () {
      expect(state.isUnlocked(1), isTrue);
      expect(state.isUnlocked(2), isTrue);
      expect(state.isUnlocked(3), isFalse);
      expect(state.isUnlocked(0), isFalse);
      expect(state.isUnlocked(99), isFalse);
    });

    test('isCompleted is true only when the quiz passed', () {
      expect(state.isCompleted(1), isTrue); // passed
      expect(state.isCompleted(2), isFalse); // failed attempt
      expect(state.isCompleted(3), isFalse); // no result
    });

    test('stateOf maps completed / available / locked', () {
      expect(state.stateOf(1), ChapterState.completed); // passed quiz
      expect(state.stateOf(2), ChapterState.available); // unlocked, not passed
      expect(state.stateOf(3), ChapterState.locked);
      expect(state.stateOf(4), ChapterState.locked);
    });

    test('completedCount counts only passed results', () {
      expect(state.completedCount, 1);
    });

    test('getChapter returns null for unknown ids', () {
      expect(state.getChapter(1)?.chapterName, 'Clase 1');
      expect(state.getChapter(99), isNull);
    });

    test('totalChapters equals the chapter list length', () {
      expect(state.totalChapters, 4);
    });
  });
}
