import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/chapter_model.dart';
import '../models/quiz_model.dart';
import '../services/db_service.dart';
import '../utils/enum_types.dart';

abstract class ChapterEvent {}

/// Initial load (or refresh) of chapters and quiz results from the DB.
class LoadChapters extends ChapterEvent {}

/// The user passed the quiz of `chapterId` with `score` correct answers.
class QuizPassed extends ChapterEvent {
  final int chapterId;
  final int score;
  QuizPassed(this.chapterId, this.score);
}

/// "Reset progress": re-locks chapters 2..N and deletes quiz results.
class ResetProgress extends ChapterEvent {}

abstract class ChapterSnapshot {
  const ChapterSnapshot();
}

class ChapterLoading extends ChapterSnapshot {}

class ChapterError extends ChapterSnapshot {
  final String message;
  ChapterError(this.message);
}

/// Immutable snapshot of the course. All derived logic lives here, pure and
/// testable (see test/chapter_state_test.dart).
class ChapterLoaded extends ChapterSnapshot {
  /// Chapters ordered by id (1..totalChapters).
  final List<ChapterModel> chapters;
  final Map<int, QuizResult> quizResults;

  const ChapterLoaded(this.chapters, this.quizResults);

  int get totalChapters => chapters.length;

  int get completedCount =>
      quizResults.values.where((r) => r.passed).length;

  /// Returns the chapter with the given id, or null.
  ChapterModel? getChapter(int id) {
    for (final c in chapters) {
      if (c.chapterID == id) return c;
    }
    return null;
  }

  bool isUnlocked(int id) {
    final chapter = getChapter(id);
    // Historical inversion: activated == 0 means unlocked (ChapterService).
    return chapter != null && !chapter.activated;
  }

  bool isCompleted(int id) => quizResults[id]?.passed ?? false;

  ChapterState stateOf(int id) {
    if (isCompleted(id)) return ChapterState.completed;
    if (isUnlocked(id)) return ChapterState.available;
    return ChapterState.locked;
  }
}

class ChapterBloc extends Bloc<ChapterEvent, ChapterSnapshot> {
  ChapterBloc() : super(ChapterLoading()) {
    on<LoadChapters>(_onLoad);
    on<QuizPassed>(_onQuizPassed);
    on<ResetProgress>(_onReset);
  }

  Future<void> _onLoad(LoadChapters event, Emitter<ChapterSnapshot> emit) async {
    try {
      final chapters = await DBService.getChapters();
      final quizResults = await DBService.getQuizResults();
      emit(ChapterLoaded(chapters, quizResults));
    } on Exception catch (e) {
      emit(ChapterError(e.toString()));
    }
  }

  Future<void> _onQuizPassed(
      QuizPassed event, Emitter<ChapterSnapshot> emit) async {
    final current = state;
    if (current is! ChapterLoaded) return;

    final previous = current.quizResults[event.chapterId];
    await DBService.saveQuizResult(QuizResult(
      chapterId: event.chapterId,
      passed: true,
      score: event.score,
      attempts: (previous?.attempts ?? 0) + 1,
    ));

    // Unlock the next chapter, if any.
    final nextId = event.chapterId + 1;
    if (nextId <= current.totalChapters) {
      final next = current.getChapter(nextId);
      if (next != null && next.activated) {
        await DBService.updateChapter(next);
      }
    }

    // Re-read both tables for a consistent snapshot.
    final chapters = await DBService.getChapters();
    final quizResults = await DBService.getQuizResults();
    emit(ChapterLoaded(chapters, quizResults));
  }

  Future<void> _onReset(
      ResetProgress event, Emitter<ChapterSnapshot> emit) async {
    await DBService.cleanProgress();
    final chapters = await DBService.getChapters();
    final quizResults = await DBService.getQuizResults();
    emit(ChapterLoaded(chapters, quizResults));
  }
}
