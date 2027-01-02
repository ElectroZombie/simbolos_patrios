import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/chapter_bloc.dart';
import '../models/chapter_model.dart';
import '../styles/button_style.dart';
import '../utils/enum_types.dart';
import '../widgets/confirm_dialog_widget.dart';
import '../widgets/error_dialog_widget.dart';

/// Contents map: 10 chapters with clear states — completed (✓), available
/// (star), locked (padlock) — and overall course progress.
class ContextualMap extends StatefulWidget {
  const ContextualMap({super.key});

  @override
  State<ContextualMap> createState() => _ContextualMapState();
}

class _ContextualMapState extends State<ContextualMap> {
  void _openChapter(ChapterModel chapter, ChapterState state) {
    if (state == ChapterState.locked) {
      errorDialogWidget(
          "Este contenido no se encuentra disponible todavía. Completa la clase anterior para desbloquearlo.",
          context);
      return;
    }
    Navigator.pushNamed(context, '/chapter_info', arguments: chapter);
  }

  @override
  Widget build(BuildContext context) {
    ColorScheme colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surfaceContainerHighest,
      appBar: AppBar(
        backgroundColor: colors.onPrimaryFixedVariant,
        foregroundColor: colors.onPrimary,
        title: const Text("CONTENIDOS", style: TextStyle(fontSize: 20)),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => Navigator.pushNamed(context, '/library'),
            icon: const Icon(Icons.search_rounded),
            style: iconButtonStyle(colors),
            tooltip: "Biblioteca de consulta",
          ),
          IconButton(
            onPressed: () async {
              final confirmed = await confirmDialogWidget(
                  "¿Deseas eliminar el progreso actual?", context);
              if (!confirmed) return;
              if (!context.mounted) return;
              context.read<ChapterBloc>().add(ResetProgress());
            },
            icon: const Icon(Icons.clear_outlined),
            style: iconButtonStyle(colors),
            tooltip: "Reiniciar progreso",
          )
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset("assets/images/landing.png", fit: BoxFit.fill),
          SafeArea(
            child: Column(children: [
              const SizedBox(height: 10),
              BlocBuilder<ChapterBloc, ChapterSnapshot>(
                builder: (context, state) => state is ChapterLoaded
                    ? _progressCard(colors, state.completedCount,
                        state.totalChapters)
                    : const SizedBox.shrink(),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: BlocBuilder<ChapterBloc, ChapterSnapshot>(
                  builder: (context, state) {
                    if (state is! ChapterLoaded) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    return ListView(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                      children: [
                        for (final row in _rows(state.totalChapters))
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                for (final id in row)
                                  _chapterButton(colors, state,
                                      state.getChapter(id)!),
                              ],
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  /// Rows of 3 / 3 / 3 / 1 chapter buttons.
  List<List<int>> _rows(int total) {
    final rows = <List<int>>[];
    for (var i = 1; i <= total; i += 3) {
      rows.add([
        for (var j = i; j < i + 3 && j <= total; j++) j
      ]);
    }
    return rows;
  }

  Widget _progressCard(ColorScheme colors, int completed, int total) {
    return Card(
      color: colors.onPrimaryFixedVariant,
      elevation: 4,
      shadowColor: colors.tertiary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text("PROGRESO DEL CURSO",
                style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.bold,
                    color: colors.onPrimary)),
            Text("$completed / $total",
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    fontFamily: "serif",
                    color: colors.onPrimary)),
          ]),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : completed / total,
              minHeight: 8,
              color: colors.primaryFixed,
              backgroundColor: colors.primary.withValues(alpha: 0.3),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _chapterButton(
      ColorScheme colors, ChapterLoaded state, ChapterModel chapter) {
    final chapterState = state.stateOf(chapter.chapterID);

    final (Icon icon, Color fill, Color iconColor) = switch (chapterState) {
      ChapterState.completed => (
          const Icon(Icons.check_circle_rounded, size: 30),
          const Color.fromARGB(255, 76, 175, 80),
          Colors.white
        ),
      ChapterState.available => (
          const Icon(Icons.star_rounded, size: 30),
          colors.primary,
          colors.onPrimary
        ),
      ChapterState.locked => (
          const Icon(Icons.lock_outline_rounded, size: 26),
          const Color.fromARGB(200, 120, 120, 120),
          const Color.fromARGB(255, 246, 246, 248)
        ),
    };

    return Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: fill,
          border: Border.all(color: colors.tertiary, width: 1.75),
          boxShadow: [
            BoxShadow(
                color: colors.tertiary.withValues(alpha: 0.5),
                spreadRadius: 1,
                blurRadius: 4,
                offset: const Offset(0, 2)),
          ],
        ),
        child: IconButton(
          onPressed: () => _openChapter(chapter, chapterState),
          icon: icon,
          color: iconColor,
          iconSize: 30,
          constraints: const BoxConstraints(minWidth: 60, minHeight: 60),
          padding: const EdgeInsets.all(14),
          tooltip: chapter.chapterName,
        ),
      ),
      const SizedBox(height: 4),
      SizedBox(
        width: 76,
        child: Text(
          "#${chapter.chapterID}",
          textAlign: TextAlign.center,
          style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              fontFamily: "serif",
              color: colors.surfaceContainerHighest),
        ),
      ),
    ]);
  }
}
