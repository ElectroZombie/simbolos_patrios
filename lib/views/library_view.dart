import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/chapter_provider.dart';
import '../services/content_service.dart';
import '../services/db_service.dart';
import '../utils/enum_types.dart';
import '../widgets/error_dialog_widget.dart';
import '../widgets/gradient.dart';

/// Reference library: search across all chapter texts. Opening a chapter
/// still requires it to be unlocked in the course sequence.
class LibraryView extends StatefulWidget {
  const LibraryView({super.key});

  @override
  State<LibraryView> createState() => _LibraryViewState();
}

class _LibraryViewState extends State<LibraryView> {
  final TextEditingController _query = TextEditingController();
  Map<int, List<String>> texts = {};
  bool loading = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (loading) {
      _load();
    }
  }

  Future<void> _load() async {
    final provider = Provider.of<ChapterProvider>(context, listen: false);
    final texts = await ContentService.loadAllChapterInfo(
        List.generate(provider.totalChapters, (i) => i + 1));
    if (mounted) {
      setState(() {
        this.texts = texts;
        loading = false;
      });
    }
  }

  Future<void> _open(int id) async {
    final provider = Provider.of<ChapterProvider>(context, listen: false);
    if (!provider.isUnlocked(id)) {
      errorDialogWidget(
          "Completa las clases anteriores para acceder a la Clase $id.", context);
      return;
    }
    final chapter = await DBService.getChapterByID(id);
    if (!mounted) return;
    Navigator.pushNamed(context, '/chapter_info', arguments: chapter);
  }

  @override
  Widget build(BuildContext context) {
    ColorScheme colors = Theme.of(context).colorScheme;
    final provider = Provider.of<ChapterProvider>(context);
    final String query = _query.text.trim().toLowerCase();

    final List<Widget> tiles = [];
    for (var id = 1; id <= provider.totalChapters; id++) {
      final chapter = provider.getChapter(id);
      final sections = texts[id] ?? const <String>[];
      if (query.isEmpty) {
        tiles.add(_chapterTile(colors, provider, id, chapter.chapterName,
            "Clase $id · ${sections.length} secciones", id));
      } else {
        for (final text in sections) {
          final hit = _snippet(text.toLowerCase(), query);
          if (hit != null) {
            tiles.add(_chapterTile(colors, provider, id, chapter.chapterName,
                "Clase $id · “$hit”", id));
            break; // one hit per chapter is enough
          }
        }
      }
    }

    return Scaffold(
      backgroundColor: colors.surfaceContainerHighest,
      appBar: AppBar(
        backgroundColor: colors.onPrimaryFixedVariant,
        foregroundColor: colors.onPrimary,
        title: const Text("BIBLIOTECA", style: TextStyle(fontSize: 20)),
        centerTitle: true,
      ),
      body: Stack(children: [
        gradient(colors),
        Column(children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Card(
              color: colors.onPrimaryFixedVariant,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: TextField(
                  controller: _query,
                  onChanged: (_) => setState(() {}),
                  style: TextStyle(color: colors.onPrimary),
                  decoration: InputDecoration(
                    hintText: query.isEmpty
                        ? "Busca un término: La Demajagua, machete, 1868…"
                        : null,
                    hintStyle: TextStyle(
                        color: colors.onPrimary.withValues(alpha: 0.7),
                        fontSize: 13),
                    icon: Icon(Icons.search_rounded, color: colors.onPrimary),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : tiles.isEmpty
                    ? _emptyState(colors, query)
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 16),
                        itemCount: tiles.length,
                        itemBuilder: (context, i) => tiles[i],
                      ),
          ),
        ]),
      ]),
    );
  }

  Widget _emptyState(ColorScheme colors, String query) {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.search_off_rounded, size: 48, color: colors.onPrimary),
        const SizedBox(height: 8),
        Text("Sin resultados para “$query”",
            style: TextStyle(color: colors.onPrimary)),
      ]),
    );
  }

  Widget _chapterTile(ColorScheme colors, ChapterProvider provider, int id,
      String name, String subtitle, int chapterId) {
    final state = provider.stateOf(id);
    final IconData icon = switch (state) {
      ChapterState.completed => Icons.check_circle_rounded,
      ChapterState.available => Icons.star_rounded,
      ChapterState.locked => Icons.lock_outline_rounded,
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Card(
        color: colors.onPrimaryFixedVariant,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          leading: Icon(icon,
              color: state == ChapterState.locked
                  ? const Color.fromARGB(200, 120, 120, 120)
                  : Colors.white),
          title: Text(name,
              style: TextStyle(
                  fontFamily: "serif",
                  fontWeight: FontWeight.bold,
                  color: colors.onPrimary)),
          subtitle: Text(subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: colors.onPrimary)),
          trailing: const Icon(Icons.chevron_right_rounded,
              color: Colors.white),
          onTap: () => _open(chapterId),
        ),
      ),
    );
  }

  /// Returns a short snippet around the first match, or null.
  String? _snippet(String text, String query) {
    final idx = text.indexOf(query);
    if (idx < 0) return null;
    final start = (idx - 40).clamp(0, text.length);
    final end = (idx + query.length + 60).clamp(0, text.length);
    return "${start > 0 ? "…" : ""}${text.substring(start, end)}${end < text.length ? "…" : ""}";
  }
}
