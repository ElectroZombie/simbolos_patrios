class QuizQuestion {
  final String question;
  final List<String> options;
  final int answer;

  const QuizQuestion({
    required this.question,
    required this.options,
    required this.answer,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) => QuizQuestion(
        question: json['question'],
        options: List<String>.from(json['options']),
        answer: json['answer'],
      );
}

/// Passing score for the chapter quiz: >= 3 of 5.
const int kQuizPassScore = 3;

class QuizResult {
  final int chapterId;
  final bool passed;
  final int score;
  final int attempts;

  const QuizResult({
    required this.chapterId,
    required this.passed,
    required this.score,
    required this.attempts,
  });

  Map<String, dynamic> toMap() => {
        'id_chapter': chapterId,
        'passed': passed ? 1 : 0,
        'score': score,
        'attempts': attempts,
      };
}
