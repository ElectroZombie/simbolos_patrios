import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:simbolos_nacionales_ult/models/quiz_model.dart';
import 'package:simbolos_nacionales_ult/services/quiz_service.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late final Database db;

  setUpAll(() async {
    db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    await QuizService.createTable(db);
  });

  test('createTable is idempotent', () async {
    // Second run over an existing table must not throw.
    await QuizService.createTable(db);
  });

  test('saveResult inserts then updates, keeping the best flow', () async {
    const result = QuizResult(
        chapterId: 1, passed: false, score: 2, attempts: 1);
    await QuizService.saveResult(db, result);

    var stored = await QuizService.getResult(db, 1);
    expect(stored, isNotNull);
    expect(stored!.passed, isFalse);
    expect(stored.score, 2);
    expect(stored.attempts, 1);

    // Retaking the quiz replaces the row with the passing score.
    const passed = QuizResult(chapterId: 1, passed: true, score: 4, attempts: 2);
    await QuizService.saveResult(db, passed);

    stored = await QuizService.getResult(db, 1);
    expect(stored!.passed, isTrue);
    expect(stored.score, 4);
    expect(stored.attempts, 2);

    // getAllResults keys by chapter.
    final all = await QuizService.getAllResults(db);
    expect(all.keys, contains(1));
    expect(all[1]!.score, 4);
  });

  test('cleanProgress removes every quiz result', () async {
    await QuizService.saveResult(
        db, const QuizResult(chapterId: 2, passed: true, score: 5, attempts: 1));
    await QuizService.cleanProgress(db);
    expect(await QuizService.getResult(db, 2), isNull);
    expect(await QuizService.getAllResults(db), isEmpty);
  });
}
