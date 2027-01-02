import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../styles/button_style.dart';

/// Compact player card for the recorded Himno Nacional (chapter 2).
class HimnoPlayer extends StatefulWidget {
  const HimnoPlayer({super.key});

  @override
  State<HimnoPlayer> createState() => _HimnoPlayerState();
}

class _HimnoPlayerState extends State<HimnoPlayer> {
  final AudioPlayer _player = AudioPlayer();
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    _player.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() => _playing = state == PlayerState.playing);
      }
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_playing) {
      await _player.stop();
    } else {
      await _player.play(AssetSource('audio/himno.mp3'));
    }
  }

  @override
  Widget build(BuildContext context) {
    var colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.onPrimaryFixedVariant,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(children: [
          IconButton(
            onPressed: _toggle,
            icon: Icon(_playing ? Icons.stop_rounded : Icons.play_arrow_rounded,
                size: 34, color: colors.onPrimary),
            style: iconButtonStyle(colors),
            tooltip: _playing ? "Detener" : "Escuchar el Himno",
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("HIMNO NACIONAL DE CUBA",
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        fontFamily: "serif",
                        color: colors.onPrimary)),
                Text(
                    _playing
                        ? "Coro Nacional CTC — reproduciendo"
                        : "Interpretado por el Coro Nacional de Cuba",
                    style: TextStyle(fontSize: 12, color: colors.onPrimary)),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}
