import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import 'social_spiral_loader.dart';

class PlayerPage extends StatefulWidget {
  const PlayerPage({super.key, required this.uri});

  final String uri;

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  late final _player = VideoPlayerController.contentUri(Uri.parse(widget.uri));
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    try {
      await _player.initialize();
      await _player.setLooping(true);
      await _player.play();
    } catch (_) {
      _failed = true;
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
    ),
    body: Center(
      child: _failed
          ? const Text(
              'Vidéo introuvable. Elle a peut-être été supprimée de la galerie.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white),
            )
          : !_player.value.isInitialized
          ? const SocialSpiralLoader()
          : GestureDetector(
              onTap: () =>
                  _player.value.isPlaying ? _player.pause() : _player.play(),
              child: AspectRatio(
                aspectRatio: _player.value.aspectRatio,
                child: VideoPlayer(_player),
              ),
            ),
    ),
    bottomNavigationBar: _player.value.isInitialized
        ? SafeArea(
            child: VideoProgressIndicator(
              _player,
              allowScrubbing: true,
              padding: const EdgeInsets.all(16),
            ),
          )
        : null,
  );
}
