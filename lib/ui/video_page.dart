import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_colors.dart';
import '../domain/download.dart';
import 'app_controller.dart';
import 'format.dart';
import 'player_page.dart';
import 'soft_widgets.dart';

/// Fiche d'une vidéo téléchargée : aperçu, informations, lecture et suppression.
class VideoPage extends StatefulWidget {
  const VideoPage({super.key, required this.record, required this.app});

  final DownloadRecord record;
  final AppController app;

  @override
  State<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage> {
  late final Future<Uint8List?> _thumbnail = widget.app.android.thumbnail(
    widget.record.uri,
  );

  void _play() => Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => PlayerPage(uri: widget.record.uri)),
  );

  Future<void> _confirmDelete() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer cette vidéo ?'),
        content: const Text('Elle sera aussi supprimée de la galerie.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (yes != true) return;
    await widget.app.delete(widget.record);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.record;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Row(
                children: [
                  CircleButton(
                    tooltip: 'Retour',
                    icon: Icons.arrow_back,
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Expanded(child: Center(child: PillLabel('Vidéo'))),
                  CircleButton(
                    tooltip: 'Partager',
                    icon: Icons.share_outlined,
                    onPressed: () => widget.app.android.share(r.uri),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                children: [
                  Center(child: _preview()),
                  const SizedBox(height: 20),
                  const Center(child: PillLabel('Reel Facebook', small: true)),
                  const SizedBox(height: 12),
                  Text(
                    r.title ?? 'Vidéo ${r.videoId}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (r.author != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      r.author!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                  const SizedBox(height: 24),
                  _details(r),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Row(
            children: [
              Expanded(
                child: SoftButton(
                  label: 'Supprimer',
                  onPressed: _confirmDelete,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GradientButton(label: 'Lire', onPressed: _play),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _preview() => GestureDetector(
    onTap: _play,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        // Format vertical d'un Reel.
        width: 150,
        height: 240,
        child: Stack(
          fit: StackFit.expand,
          children: [
            FutureBuilder(
              future: _thumbnail,
              builder: (context, s) => s.data == null
                  ? const ColoredBox(color: AppColors.surfaceMuted)
                  : Image.memory(s.data!, fit: BoxFit.cover),
            ),
            const Center(
              child: Icon(
                Icons.play_circle_fill,
                size: 56,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _details(DownloadRecord r) {
    final rows = [
      'Téléchargée le ${formatDate(r.downloadedAt)}',
      'Taille : ${formatSize(r.sizeBytes)}',
      'Enregistrée dans la galerie',
    ];
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.all(Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Détails',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          for (var i = 0; i < rows.length; i++)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.text,
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                    child: Text(
                      (i + 1).toString().padLeft(2, '0'),
                      style: const TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(rows[i]),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
