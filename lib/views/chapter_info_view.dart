import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/chapter_bloc.dart';
import '../blocs/settings_bloc.dart';
import '../models/chapter_model.dart';
import '../services/db_service.dart';
import '../services/content_service.dart';
import '../styles/button_style.dart';
import '../widgets/gradient.dart';
import '../widgets/himno_player.dart';
import '../widgets/section_divider.dart';
import '../widgets/zoomable_image.dart';

class ChapterInfo extends StatefulWidget {
  const ChapterInfo({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _ChapterInfoState createState() => _ChapterInfoState();
}

class _ChapterInfoState extends State<ChapterInfo> {
  ChapterModel chapter = ChapterModel.nullChapter();
  List<String> info = List.empty(growable: true);
  Map<int, bool> sectionImages = {};
  bool loading = true;
  bool speaking = false;

  late FlutterTts _tts;

  @override
  void initState() {
    super.initState();
    _tts = FlutterTts();
    _tts.setLanguage("es-ES");
    _tts.setSpeechRate(0.45);
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => speaking = false);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ChapterModel? routeChapter =
        ModalRoute.of(context)?.settings.arguments as ChapterModel?;
    final chapter = routeChapter ?? this.chapter;
    if (chapter.chapterID != this.chapter.chapterID) {
      this.chapter = chapter;
      _loadContent();
    }
  }

  Future<void> _loadContent() async {
    final info = await ContentService.loadChapterInfo(chapter.chapterID);
    final Map<int, bool> images = {};
    for (var i = 0; i < info.length; i++) {
      images[i] = await ContentService.hasSectionImage(chapter.chapterID, i);
    }
    if (mounted) {
      setState(() {
        this.info = info;
        sectionImages = images;
        loading = false;
      });
    }
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  Future<void> _toggleReading() async {
    if (speaking) {
      await _tts.stop();
      setState(() => speaking = false);
    } else {
      await _tts.speak(info.join(" \n "));
      setState(() => speaking = true);
    }
  }

  Future<void> goToChapter(int id) async {
    if (id < 1 || id > 10) return;
    final chapter = await DBService.getChapterByID(id);
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/chapter_info', arguments: chapter);
  }

  @override
  Widget build(BuildContext context) {
    var colors = Theme.of(context).colorScheme;
    final int id = chapter.chapterID;

    return Scaffold(
      backgroundColor: colors.surfaceContainerHighest,
      appBar: AppBar(
        backgroundColor: colors.onPrimaryFixedVariant,
        foregroundColor: colors.onPrimary,
        title: Text("CLASE #$id"),
        leading: const BackButton(),
        centerTitle: true,
      ),
      body: Stack(children: [
        gradient(colors),
        loading
            ? const Center(child: CircularProgressIndicator())
            : GestureDetector(
                onHorizontalDragEnd: (details) {
                  final v = details.primaryVelocity ?? 0;
                  if (v > 300) {
                    goToChapter(id - 1);
                  } else if (v < -300 && _canGoNext(id)) {
                    goToChapter(id + 1);
                  }
                },
                child: BlocBuilder<SettingsBloc, SettingsState>(
                  builder: (context, settings) => ListView(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                    children: [
                      _heroCard(colors),
                      _readingToolbar(context, colors, settings),
                      const SizedBox(height: 4),
                      ..._sections(colors, settings),
                      if (id == 2) ...[
                        sectionDivider(colors),
                        const HimnoPlayer(),
                      ],
                      sectionDivider(colors),
                      _evaluationCard(context, colors, id),
                      const SizedBox(height: 10),
                      _navBar(context, colors, id),
                    ],
                  ),
                ),
              ),
      ]),
    );
  }

  /// Whether the next chapter is already unlocked (quiz passed).
  bool _canGoNext(int id) {
    final state = context.read<ChapterBloc>().state;
    if (state is! ChapterLoaded) return false;
    return id + 1 <= state.totalChapters && state.isUnlocked(id + 1);
  }

  Widget _heroCard(ColorScheme colors) {
    return Card(
      color: colors.onPrimaryFixedVariant,
      elevation: 4,
      shadowColor: colors.tertiary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(children: [
          Text("CLASE ${chapter.chapterID}",
              style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 2,
                  color: colors.onPrimary)),
          const SizedBox(height: 6),
          Text(chapter.chapterName,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 22,
                  fontFamily: "serif",
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                  color: colors.onPrimary)),
          const SizedBox(height: 6),
          Text(
              speaking
                  ? "Lectura en voz alta activada"
                  : "${info.length} secciones · desliza para navegar",
              style: TextStyle(fontSize: 12, color: colors.onPrimary)),
        ]),
      ),
    );
  }

  Widget _readingToolbar(
      BuildContext context, ColorScheme colors, SettingsState settings) {
    return Card(
      color: colors.onPrimaryFixedVariant,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          IconButton(
              onPressed: () =>
                  context.read<SettingsBloc>().add(ChangeFontScale(-0.1)),
              icon: const Icon(Icons.text_decrease),
              tooltip: "Reducir texto"),
          Text("${(settings.fontScale * 100).round()}%",
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: colors.onPrimary)),
          IconButton(
              onPressed: () =>
                  context.read<SettingsBloc>().add(ChangeFontScale(0.1)),
              icon: const Icon(Icons.text_increase),
              tooltip: "Aumentar texto"),
          IconButton(
              onPressed: _toggleReading,
              icon: Icon(speaking ? Icons.stop_circle : Icons.record_voice_over),
              tooltip: speaking ? "Detener lectura" : "Leer en voz alta"),
          IconButton(
              onPressed: () =>
                  context.read<SettingsBloc>().add(ToggleHighContrast()),
              icon: const Icon(Icons.contrast),
              tooltip: "Alto contraste"),
        ]),
      ),
    );
  }

  List<Widget> _sections(ColorScheme colors, SettingsState settings) {
    final List<Widget> out = [];
    for (var i = 0; i < info.length; i++) {
      out.add(sectionDivider(colors));
      out.add(Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 6),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
                color: colors.primaryFixed,
                borderRadius: BorderRadius.circular(20)),
            child: Text("${i + 1}",
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: colors.onPrimary)),
          ),
          const SizedBox(width: 8),
          Text("Sección ${i + 1} de ${info.length}",
              style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w600,
                  color: colors.primaryFixed)),
        ]),
      ));
      if (sectionImages[i] ?? false) {
        out.add(zoomableImage(
            "assets/images/info_${chapter.chapterID}_${i + 1}.png", colors));
      }
      out.add(_textCard(colors, info[i], settings.fontScale));
    }
    return out;
  }

  Widget _textCard(ColorScheme colors, String text, double fontScale) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Card(
      color: const Color.fromARGB(0, 0, 0, 0),
      shape: RoundedRectangleBorder(
          side: BorderSide(color: colors.tertiary, width: 1.75),
          borderRadius: BorderRadius.circular(5)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(text,
            softWrap: true,
            textAlign: TextAlign.justify,
            style: TextStyle(
                fontSize: 14 * fontScale,
                height: 1.45,
                color: colors.surfaceContainerHighest)),
      ),
    );
  }

  Widget _evaluationCard(BuildContext context, ColorScheme colors, int id) {
    return BlocBuilder<ChapterBloc, ChapterSnapshot>(
      builder: (context, chapterState) {
        final loaded = chapterState is ChapterLoaded;
        final completed = loaded && chapterState.isCompleted(id);
        final result = loaded ? chapterState.quizResults[id] : null;
        final hasNext = loaded && id < chapterState.totalChapters;

        return Card(
          color: colors.onPrimaryFixedVariant,
          elevation: 3,
          shadowColor: colors.tertiary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(completed ? Icons.verified_rounded : Icons.quiz_rounded,
                    size: 30, color: colors.onPrimary),
                const SizedBox(width: 8),
                Text(completed ? "CLASE COMPLETADA" : "EVALUACIÓN",
                    style: TextStyle(
                        fontSize: 15,
                        fontFamily: "serif",
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                        color: colors.onPrimary)),
              ]),
              const SizedBox(height: 6),
              Text(
                  completed
                      ? "Puntaje: ${result?.score ?? 0} de 5${hasNext ? " · La Clase ${id + 1} está desbloqueada" : ""}"
                      : "Cuestionario de 5 preguntas. Aprueba con 3 para ${hasNext ? "desbloquear la Clase ${id + 1}" : "completar el curso"}.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: colors.onPrimary)),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.pushReplacementNamed(context, '/quiz',
                    arguments: id),
                style: buttonStyle(colors),
                child: Text(completed ? "REPASAR" : "COMENZAR"),
              ),
            ]),
          ),
        );
      },
    );
  }

  Widget _navBar(BuildContext context, ColorScheme colors, int id) {
    return BlocBuilder<ChapterBloc, ChapterSnapshot>(
      builder: (context, chapterState) {
        final loaded = chapterState is ChapterLoaded;
        final hasNext = loaded && id < chapterState.totalChapters;
        final canNext = _canGoNext(id);

        Widget next;
        if (hasNext) {
          next = Tooltip(
            message: canNext
                ? "Clase ${id + 1}"
                : "Aprueba el cuestionario para desbloquear la Clase ${id + 1}",
            child: IconButton(
              onPressed: canNext ? () => goToChapter(id + 1) : null,
              icon: const Icon(Icons.arrow_circle_right_outlined),
              iconSize: 40,
              style: iconButtonStyle(colors),
            ),
          );
        } else {
          next = TextButton.icon(
            onPressed: loaded && chapterState.isCompleted(id)
                ? () => Navigator.of(context)
                    .pushNamedAndRemoveUntil('/contextual_map', (r) => false)
                : null,
            style: buttonStyle(colors),
            icon: const Icon(Icons.flag_rounded, size: 16),
            label: const Text("TERMINAR"),
          );
        }

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: id > 1 ? () => goToChapter(id - 1) : null,
              icon: const Icon(Icons.arrow_circle_left_outlined),
              iconSize: 40,
              style: iconButtonStyle(colors),
            ),
            next,
          ],
        );
      },
    );
  }
}
