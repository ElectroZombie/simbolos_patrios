import 'package:sqflite/sqflite.dart';

import '../models/quiz_model.dart';

class QuizService {
  static Future<void> createTable(Database db) async {
    await db.execute(
        "CREATE TABLE IF NOT EXISTS quiz_result (id_chapter INTEGER PRIMARY KEY, passed INTEGER, score INTEGER, attempts INTEGER)");
  }

  static Future<void> saveResult(Database db, QuizResult result) async {
    final updated = await db.update('quiz_result', result.toMap(),
        where: 'id_chapter = ?', whereArgs: [result.chapterId]);
    if (updated == 0) {
      await db.insert('quiz_result', result.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  static Future<QuizResult?> getResult(Database db, int chapterId) async {
    final rows = await db
        .query('quiz_result', where: 'id_chapter = ?', whereArgs: [chapterId]);
    if (rows.isEmpty) return null;
    return QuizResult(
      chapterId: rows[0]['id_chapter'] as int,
      passed: rows[0]['passed'] == 1,
      score: rows[0]['score'] as int,
      attempts: rows[0]['attempts'] as int,
    );
  }

  static Future<Map<int, QuizResult>> getAllResults(Database db) async {
    final rows = await db.query('quiz_result');
    return {
      for (final row in rows)
        row['id_chapter'] as int: QuizResult(
          chapterId: row['id_chapter'] as int,
          passed: row['passed'] == 1,
          score: row['score'] as int,
          attempts: row['attempts'] as int,
        )
    };
  }

  static Future<void> cleanProgress(Database db) async {
    await db.delete('quiz_result');
  }
}
