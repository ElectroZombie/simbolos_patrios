import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/quiz_model.dart';
import '../providers/chapter_provider.dart';
import '../services/content_service.dart';
import '../styles/button_style.dart';
import '../widgets/gradient.dart';

/// End-of-chapter quiz. Passing (>= kQuizPassScore) completes the chapter
/// and unlocks the next one.
class QuizView extends StatefulWidget {
  const QuizView({super.key});

  @override
  State<QuizView> createState() => _QuizViewState();
}

class _QuizViewState extends State<QuizView> {
  int chapterId = 1;
  List<QuizQuestion> questions = [];
  int current = 0;
  int? selected;
  int score = 0;
  bool finished = false;
  bool loading = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (loading) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is int) chapterId = args;
      _load();
    }
  }

  Future<void> _load() async {
    final questions = await ContentService.loadQuiz(chapterId);
    if (mounted) {
      setState(() {
        this.questions = questions;
        loading = false;
      });
    }
  }

  void _reset() {
    setState(() {
      current = 0;
      selected = null;
      score = 0;
      finished = false;
    });
  }

  void _answer(int option) {
    if (selected != null) return;
    setState(() {
      selected = option;
      if (option == questions[current].answer) score++;
    });
  }

  Future<void> _next() async {
    if (selected == null) return;
    if (current < questions.length - 1) {
      setState(() {
        current++;
        selected = null;
      });
    } else {
      final passed = score >= kQuizPassScore;
      if (passed) {
        await Provider.of<ChapterProvider>(context, listen: false)
            .markQuizPassed(chapterId, score);
      }
      setState(() => finished = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    var colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surfaceContainerHighest,
      appBar: AppBar(
        backgroundColor: colors.onPrimaryFixedVariant,
        foregroundColor: colors.onPrimary,
        centerTitle: true,
        title: Text("CUESTIONARIO · CLASE $chapterId"),
      ),
      body: Stack(children: [
        gradient(colors),
        SafeArea(
          child: loading
              ? const Center(child: CircularProgressIndicator())
              : finished
                  ? _resultScreen(context, colors)
                  : _questionScreen(context, colors),
        ),
      ]),
    );
  }

  Widget _questionScreen(BuildContext context, ColorScheme colors) {
    final q = questions[current];
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Column(children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Pregunta ${current + 1} de ${questions.length}",
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: colors.surfaceContainerHighest)),
              Text("Acertadas: $score",
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: colors.surfaceContainerHighest)),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: (current + (selected != null ? 1 : 0)) / questions.length,
            color: colors.primaryFixed,
            backgroundColor: colors.onPrimaryFixedVariant,
          ),
        ]),
      ),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          children: [
            Card(
              color: colors.onPrimaryFixedVariant,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(q.question,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 17,
                        height: 1.3,
                        fontFamily: "serif",
                        fontWeight: FontWeight.bold,
                        color: colors.onPrimary)),
              ),
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < q.options.length; i++)
              _optionButton(colors, q, i),
            const SizedBox(height: 10),
            if (selected != null)
              Center(
                child: TextButton.icon(
                  onPressed: _next,
                  style: buttonStyle(colors),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                  label: Text(current == questions.length - 1
                      ? "VER RESULTADO"
                      : "SIGUIENTE"),
                ),
              ),
          ],
        ),
      ),
    ]);
  }

  Widget _optionButton(ColorScheme colors, QuizQuestion q, int i) {
    int state = 0;
    if (selected != null) {
      if (i == q.answer) {
        state = 1;
      } else if (i == selected) {
        state = 2;
      } else {
        state = 3;
      }
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          onPressed: selected == null ? () => _answer(i) : null,
          style: quizOptionStyle(colors, state),
          child: Text("${String.fromCharCode(65 + i)}. ${q.options[i]}"),
        ),
      ),
    );
  }

  Widget _resultScreen(BuildContext context, ColorScheme colors) {
    final passed = score >= kQuizPassScore;
    final provider = Provider.of<ChapterProvider>(context, listen: false);
    final bool hasNext = chapterId < provider.totalChapters;

    return Center(
      child: Card(
        margin: const EdgeInsets.all(24),
        color: colors.onPrimaryFixedVariant,
        elevation: 6,
        shadowColor: colors.tertiary,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(
                passed
                    ? Icons.emoji_events_rounded
                    : Icons.replay_circle_filled_rounded,
                size: 72,
                color: passed ? Colors.amber : colors.onPrimary),
            const SizedBox(height: 8),
            Text(
                passed
                    ? "¡APROBASTE!"
                    : "NO APROBASTE ESTA VEZ",
                style: TextStyle(
                    fontSize: 24,
                    fontFamily: "serif",
                    fontWeight: FontWeight.bold,
                    color: colors.onPrimary)),
            const SizedBox(height: 6),
            Text("Obtuviste $score de ${questions.length} respuestas",
                style: TextStyle(fontSize: 14, color: colors.onPrimary)),
            const SizedBox(height: 4),
            Text(
                passed
                    ? (hasNext
                        ? "La Clase ${chapterId + 1} ya está disponible en los contenidos."
                        : "Has completado el curso. ¡Felicidades!")
                    : "Necesitas $kQuizPassScore aciertos. Repasa la clase y vuelve a intentarlo.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: colors.onPrimary)),
            const SizedBox(height: 16),
            TextButton(
              onPressed: _reset,
              style: buttonStyle(colors),
              child: const Text("REINTENTAR"),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: buttonStyle(colors),
              child: const Text("CONTENIDOS"),
            ),
          ]),
        ),
      ),
    );
  }
}
