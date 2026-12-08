import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../core/theme/app_colors.dart';
import 'soft_widgets.dart';

/// Indicateur de chargement : une spirale qui tourne, entourée de logos de
/// réseaux sociaux qui apparaissent au hasard, glissent autour puis s'effacent.
class SocialSpiralLoader extends StatefulWidget {
  const SocialSpiralLoader({super.key, this.size = 180});

  final double size;

  @override
  State<SocialSpiralLoader> createState() => _SocialSpiralLoaderState();
}

class _Network {
  const _Network(this.icon, this.color, {this.background = AppColors.surface});

  final FaIconData icon;
  final Color color;
  final Color background;
}

const _networks = [
  _Network(FontAwesomeIcons.facebook, Color(0xFF1877F2)),
  _Network(FontAwesomeIcons.whatsapp, Color(0xFF25D366)),
  _Network(FontAwesomeIcons.youtube, Color(0xFFFF0000)),
  _Network(
    FontAwesomeIcons.snapchat,
    Color(0xFF000000),
    background: Color(0xFFFFFC00),
  ),
  _Network(FontAwesomeIcons.instagram, Color(0xFFE4405F)),
  _Network(FontAwesomeIcons.tiktok, Color(0xFF000000)),
  _Network(FontAwesomeIcons.telegram, Color(0xFF26A5E4)),
  _Network(FontAwesomeIcons.xTwitter, Color(0xFF000000)),
];

class _Bubble {
  _Bubble(this.network, this.angle, this.bornAt);

  final _Network network;
  final double angle;
  final Duration bornAt;
}

const _bubbleSize = 42.0;
const _bubbleLifetime = Duration(milliseconds: 1800);
const _spiralTurnSeconds = 1.2;

class _SocialSpiralLoaderState extends State<SocialSpiralLoader>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final _random = Random();
  final _bubbles = <_Bubble>[];
  Duration _now = Duration.zero;
  Duration _nextSpawn = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _tick(Duration elapsed) {
    setState(() {
      _now = elapsed;
      _bubbles.removeWhere((b) => elapsed - b.bornAt > _bubbleLifetime);
      if (elapsed >= _nextSpawn) {
        _spawn(elapsed);
        _nextSpawn =
            elapsed + Duration(milliseconds: 250 + _random.nextInt(400));
      }
    });
  }

  /// Ajoute un réseau qui n'est pas déjà affiché, à un angle au hasard.
  void _spawn(Duration elapsed) {
    final shown = _bubbles.map((b) => b.network).toSet();
    final candidates = _networks.where((n) => !shown.contains(n)).toList();
    if (candidates.isEmpty) return;
    final network = candidates[_random.nextInt(candidates.length)];
    _bubbles.add(_Bubble(network, _random.nextDouble() * 2 * pi, elapsed));
  }

  @override
  Widget build(BuildContext context) {
    final seconds = _now.inMicroseconds / Duration.microsecondsPerSecond;
    return SizedBox.square(
      dimension: widget.size,
      child: Stack(
        children: [
          Center(
            child: CustomPaint(
              size: Size.square(widget.size * 0.55),
              painter: _SpiralPainter(
                rotation: 2 * pi * seconds / _spiralTurnSeconds,
              ),
            ),
          ),
          for (final b in _bubbles) _bubble(b),
        ],
      ),
    );
  }

  Widget _bubble(_Bubble b) {
    final progress =
        (_now - b.bornAt).inMicroseconds / _bubbleLifetime.inMicroseconds;
    // Monte puis redescend : 0 à la naissance, 1 à mi-vie, 0 à la fin.
    final visibility = sin(pi * progress.clamp(0.0, 1.0));
    // Chaque logo parcourt un quart de tour pendant sa vie.
    final angle = b.angle + progress * pi / 2;
    final orbit = widget.size / 2 - _bubbleSize / 2;
    final center = widget.size / 2;
    return Positioned(
      left: center + orbit * cos(angle) - _bubbleSize / 2,
      top: center + orbit * sin(angle) - _bubbleSize / 2,
      child: Opacity(
        opacity: visibility,
        child: Transform.scale(
          scale: 0.5 + 0.5 * visibility,
          child: Container(
            width: _bubbleSize,
            height: _bubbleSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: b.network.background,
              shape: BoxShape.circle,
              boxShadow: softShadow,
            ),
            child: FaIcon(b.network.icon, size: 22, color: b.network.color),
          ),
        ),
      ),
    );
  }
}

/// Spirale d'Archimède : transparente au centre, nette à l'extérieur.
class _SpiralPainter extends CustomPainter {
  _SpiralPainter({required this.rotation});

  final double rotation;

  static const _turns = 3;
  static const _steps = 180;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final maxRadius = size.shortestSide / 2;
    final paint = Paint()
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    var previous = center;
    for (var i = 1; i <= _steps; i++) {
      final t = i / _steps;
      final angle = rotation + t * _turns * 2 * pi;
      final current = center + Offset(cos(angle), sin(angle)) * maxRadius * t;
      paint.color = Color.lerp(
        AppColors.primaryLight,
        AppColors.primary,
        t,
      )!.withValues(alpha: t);
      canvas.drawLine(previous, current, paint);
      previous = current;
    }
  }

  @override
  bool shouldRepaint(_SpiralPainter old) => old.rotation != rotation;
}
