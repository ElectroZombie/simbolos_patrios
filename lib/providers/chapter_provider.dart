import 'package:flutter/foundation.dart';

import '../models/chapter_model.dart';
import '../models/quiz_model.dart';
import '../services/db_service.dart';
import '../utils/enum_types.dart';

/// Course state: 10 chapters unlocked sequentially, completed by passing
/// the end-of-chapter quiz (>= 3 of 5). Extends ChangeNotifier.
class ChapterProvider extends ChangeNotifier {
  List<ChapterModel> chapters = [ChapterModel.nullChapter()];
  Map<int, QuizResult> quizResults = {};

  List<ChapterModel> getChapters() => chapters;

  ChapterModel getChapter(int pos) => chapters[pos];

  int get totalChapters => chapters.length - 1;

  int get completedCount =>
      quizResults.values.where((r) => r.passed).length;

  /// Whether a chapter can be opened (unlocked in the course sequence).
  bool isUnlocked(int id) =>
      id >= 1 && id <= totalChapters && chapters[id].activated;

  /// Whether the chapter quiz was passed.
  bool isCompleted(int id) => quizResults[id]?.passed ?? false;

  ChapterState stateOf(int id) {
    if (isCompleted(id)) return ChapterState.completed;
    if (isUnlocked(id)) return ChapterState.available;
    return ChapterState.locked;
  }

  setValues() async {
    await loadChapters();
    await loadQuizResults();
    notifyListeners();
  }

  /// Called when a quiz is passed: records the result and unlocks the next
  /// chapter in the course.
  Future<void> markQuizPassed(int id, int score) async {
    final previous = quizResults[id];
    await DBService.saveQuizResult(QuizResult(
      chapterId: id,
      passed: true,
      score: score,
      attempts: (previous?.attempts ?? 0) + 1,
    ));
    if (id + 1 <= totalChapters && !chapters[id + 1].activated) {
      chapters[id + 1].activated = true;
      DBService.updateChapter(await DBService.getChapterByID(id + 1));
    }
    await loadQuizResults();
    notifyListeners();
  }

  cleanProgress() async {
    for (int i = 2; i < chapters.length; i++) {
      chapters[i].activated = false;
    }
    await DBService.cleanProgress();
    await loadQuizResults();
    notifyListeners();
  }

  loadChapters() async {
    List<ChapterModel> chaptersDB = await DBService.getChapters();
    chapters = [ChapterModel.nullChapter()] + chaptersDB;
  }

  loadQuizResults() async {
    quizResults = await DBService.getQuizResults();
  }
}
