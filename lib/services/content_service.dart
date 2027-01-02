import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/quiz_model.dart';

/// Loads chapter content (text, quizzes, images) bundled in assets.
class ContentService {
  /// Text sections of a chapter, from assets/json/chapter_info_<id>.json.
  static Future<List<String>> loadChapterInfo(int id) async {
    final json =
        await rootBundle.loadString('assets/json/chapter_info_$id.json');
    final List<dynamic> data = jsonDecode(json);
    return [for (final item in data) item['info'] as String];
  }

  /// Quiz questions of a chapter, from assets/json/quiz_<id>.json.
  static Future<List<QuizQuestion>> loadQuiz(int id) async {
    final json = await rootBundle.loadString('assets/json/quiz_$id.json');
    final List<dynamic> data = jsonDecode(json);
    return [
      for (final item in data) QuizQuestion.fromJson(item),
    ];
  }

  /// Whether a chapter section has an illustration, i.e. the asset
  /// assets/images/info_<id>_<n>.png exists. Chapters 1-6 have images;
  /// the newer chapters (7-10) render a text-only section card.
  static Future<bool> hasSectionImage(int id, int n) async {
    try {
      await rootBundle.load('assets/images/info_${id}_${n + 1}.png');
      return true;
    } on FlutterError {
      return false;
    }
  }

  /// All chapter texts, for the search library. Key: chapter id.
  static Future<Map<int, List<String>>> loadAllChapterInfo(
      List<int> ids) async {
    final result = <int, List<String>>{};
    for (final id in ids) {
      try {
        result[id] = await loadChapterInfo(id);
      } on FlutterError {
        // A missing chapter file simply has no searchable text.
      }
    }
    return result;
  }
}
