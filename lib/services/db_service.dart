import 'dart:io';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';

import '../models/chapter_model.dart';
import '../models/quiz_model.dart';
import './chapter_service.dart';
import './quiz_service.dart';

class DBService {
  /// The chapters of the course, in order. 1..6 are the classic national
  /// symbols; 7..10 extend it with related symbols and history.
  static const List<String> chapterNames = [
    "La Bandera de la Estrella Solitaria",
    "El Himno de Bayamo",
    "El Escudo de la Palma Real",
    "La Flor Mariposa",
    "El Tocororo",
    "La Palma Real",
    "La Bandera de La Demajagua",
    "El Machete Mambí",
    "José Martí, el Apóstol",
    "Carlos Manuel de Céspedes, Padre de la Patria",
  ];

  static Future<Database> _openDB() async {
    Database db;
    if (Platform.isAndroid) {
      db = await openDatabase(
        join(await getDatabasesPath(), 'route.db'),
        onCreate: (db, version) async {
          await db.execute(
              "CREATE TABLE chapter (id_chapter INTEGER PRIMARY KEY, name_chapter TEXT, activated BOOLEAN)");
        },
        version: 1,
      );
    } else {
      db = await databaseFactoryFfi.openDatabase(
          join(await getDatabasesPath(), 'testdb.db'),
          options: OpenDatabaseOptions(
            version: 1,
            onCreate: (db, version) async {
              await db.execute(
                  "CREATE TABLE chapter (id_chapter INTEGER PRIMARY KEY, name_chapter TEXT, activated BOOL)");
            },
          ));
    }
    // Idempotent schema upgrade: quiz results coexist with existing installs.
    await QuizService.createTable(db);
    return db;
  }

  /// Idempotent seeding: INSERT OR IGNORE keeps existing rows (and the user's
  /// progress) untouched, and adds chapters 7..10 to installs from older versions.
  static Future<void> initializeDB() async {
    await insertChapters(chapterNames);
  }

  static Future<List<ChapterModel>> getChapters() async {
    Database db = await _openDB();
    return await ChapterService.getChapters(db);
  }

  static Future<ChapterModel> getChapterByID(int id) async {
    Database db = await _openDB();
    return await ChapterService.getChapterByID(db, id);
  }

  static Future<void> insertChapters(List<String> chapters) async {
    Database db = await _openDB();
    await ChapterService.insertChapters(db, chapters);
  }

  static Future<void> updateChapter(ChapterModel chapter) async {
    Database db = await _openDB();
    await ChapterService.updateChapter(db, chapter);
  }

  static Future<void> cleanProgress() async {
    Database db = await _openDB();
    await ChapterService.cleanProgress(db, chapterNames.length);
    await QuizService.cleanProgress(db);
  }

  static Future<Map<int, QuizResult>> getQuizResults() async {
    Database db = await _openDB();
    return QuizService.getAllResults(db);
  }

  static Future<QuizResult?> getQuizResult(int chapterId) async {
    Database db = await _openDB();
    return QuizService.getResult(db, chapterId);
  }

  static Future<void> saveQuizResult(QuizResult result) async {
    Database db = await _openDB();
    await QuizService.saveResult(db, result);
  }
}
